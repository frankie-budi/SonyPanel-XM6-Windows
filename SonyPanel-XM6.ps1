# SonyPanel-XM6.ps1 - panel kontrol Sony WH-1000XM6 untuk Windows, bahasa Indonesia + Inggris
# Turunan dari SonyXM5Panel, disesuaikan ke XM6: sub-tipe 0x19, satu perintah per ACK,
# tanpa tombol Speak-to-Chat, status tombol hanya berubah setelah dikonfirmasi headphone.
# Sumber: https://github.com/pachellber-marine/SonyXM5Panel
#
# MIT License
#
# Copyright (c) 2026 pachellber-marine
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.


$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
Add-Type -AssemblyName System.Runtime.WindowsRuntime

$SPP_UUID = [Guid]'956c7b26-d49a-4ba8-b03f-b17d393cb6e2'

$dllFile = Join-Path $env:TEMP 'BtStream_xm6.dll'
if (-not (Test-Path $dllFile)) {
  $btCs = @'
using System;
using Windows.Networking.Sockets;
using Windows.Storage.Streams;

public static class BtStream
{
    public static object MakeWriter(object socketObj)
    {
        var s = (StreamSocket)socketObj;
        return new DataWriter(s.OutputStream);
    }
    public static object MakeReader(object socketObj)
    {
        var s = (StreamSocket)socketObj;
        var r = new DataReader(s.InputStream);
        r.InputStreamOptions = InputStreamOptions.Partial;
        return r;
    }
    public static uint Write(object writerObj, byte[] data)
    {
        var w = (DataWriter)writerObj;
        w.WriteBytes(data);
        return AwaitOp<uint>((Windows.Foundation.IAsyncOperation<uint>)w.StoreAsync(), 10000);
    }
    static Windows.Foundation.IAsyncOperation<uint> pendingLoad = null;
    static object pendingReader = null;
    static System.Threading.ManualResetEvent loadEvt = new System.Threading.ManualResetEvent(false);
    public static byte[] ReadPoll(object readerObj, int timeoutMs)
    {
        var r = (DataReader)readerObj;
        if (!object.ReferenceEquals(pendingReader, readerObj))
        {
            pendingReader = readerObj; pendingLoad = null;
            loadEvt = new System.Threading.ManualResetEvent(false);
        }
        var evt = loadEvt;
        if (pendingLoad == null)
        {
            pendingLoad = r.LoadAsync(512);
            pendingLoad.Completed = (o, s) => { evt.Set(); };
        }
        if (!loadEvt.WaitOne(timeoutMs)) return null;
        var op = pendingLoad; pendingLoad = null; loadEvt.Reset();
        if (op.Status != Windows.Foundation.AsyncStatus.Completed) throw new Exception("read fail: " + op.ErrorCode);
        uint n = op.GetResults();
        if (n == 0) throw new Exception("EOF");
        byte[] buf = new byte[n];
        r.ReadBytes(buf);
        return buf;
    }
    static T AwaitOp<T>(Windows.Foundation.IAsyncOperation<T> op, int timeoutMs)
    {
        var done = new System.Threading.ManualResetEvent(false);
        op.Completed = (o, s) => { if (s != Windows.Foundation.AsyncStatus.Started) done.Set(); };
        if (!done.WaitOne(timeoutMs))
        {
            try { op.Cancel(); } catch { }
            done.WaitOne(500);
            throw new TimeoutException("winrt op timeout");
        }
        if (op.Status != Windows.Foundation.AsyncStatus.Completed) throw new Exception("winrt op failed: " + op.ErrorCode);
        return op.GetResults();
    }
    public static void CloseWriter(object w) { ((DataWriter)w).Dispose(); }
    public static void CloseReader(object r) { ((DataReader)r).Dispose(); }
    public static void CloseSocket(object s) { ((StreamSocket)s).Dispose(); }
}
'@
  $csFile = Join-Path $env:TEMP 'BtStream_xm6.cs'
  [IO.File]::WriteAllText($csFile, $btCs, (New-Object System.Text.UTF8Encoding $true))
  $csc = "$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
  $swr = Get-ChildItem "$env:windir\Microsoft.NET\assembly\GAC_MSIL\System.Runtime\v4.0_4.0.*\System.Runtime.dll" | Select-Object -First 1
  & $csc /nologo /t:library /out:"$dllFile" /r:"$($swr.FullName)" `
    /r:"$env:windir\System32\WinMetadata\Windows.Foundation.winmd" `
    /r:"$env:windir\System32\WinMetadata\Windows.Networking.winmd" `
    /r:"$env:windir\System32\WinMetadata\Windows.Storage.winmd" `
    "$csFile"
  if ($LASTEXITCODE -ne 0) { throw "BtStream compile failed" }
}
[void][Reflection.Assembly]::LoadFrom($dllFile)
[void][Windows.Devices.Bluetooth.BluetoothDevice, Windows.Devices.Bluetooth, ContentType=WindowsRuntime]
[void][Windows.Devices.Bluetooth.Rfcomm.RfcommServiceId, Windows.Devices.Bluetooth.Rfcomm, ContentType=WindowsRuntime]
[void][Windows.Devices.Bluetooth.Rfcomm.RfcommDeviceService, Windows.Devices.Bluetooth.Rfcomm, ContentType=WindowsRuntime]
[void][Windows.Devices.Bluetooth.Rfcomm.RfcommDeviceServicesResult, Windows.Devices.Bluetooth.Rfcomm, ContentType=WindowsRuntime]
[void][Windows.Devices.Enumeration.DeviceInformation, Windows.Devices.Enumeration, ContentType=WindowsRuntime]
[void][Windows.Networking.Sockets.StreamSocket, Windows.Networking.Sockets, ContentType=WindowsRuntime]

$script:asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
  $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and
  $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function Await($op, [Type]$resultType, [int]$timeoutMs = 15000) {
  $asTask = $script:asTaskGeneric.MakeGenericMethod($resultType)
  $netTask = $asTask.Invoke($null, @($op))
  if (-not $netTask.Wait($timeoutMs)) { throw "WinRT timeout" }
  return $netTask.Result
}
function AwaitAction($action, [int]$timeoutMs = 15000) {
  $asTaskAction = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and
    $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncAction' })[0]
  $netTask = $asTaskAction.Invoke($null, @($action))
  try {
    if (-not $netTask.Wait($timeoutMs)) { throw "WinRT timeout" }
  } catch {
    $agg = $_.Exception.InnerException
    if ($agg -and $agg.InnerExceptions.Count -gt 0) {
      $msgs = ($agg.InnerExceptions | ForEach-Object { $_.Message + ' (' + $_.HResult.ToString('X') + ')' }) -join ' | '
      throw "RFCOMM connect failed: $msgs"
    }
    throw
  }
}

function New-Frame([byte]$type, [byte]$seq, [byte[]]$payload) {
  $body = New-Object System.Collections.Generic.List[byte]
  $body.Add($type); $body.Add($seq)
  $len = $payload.Length
  $body.Add([byte](($len -shr 24) -band 0xFF)); $body.Add([byte](($len -shr 16) -band 0xFF))
  $body.Add([byte](($len -shr 8) -band 0xFF));  $body.Add([byte]($len -band 0xFF))
  foreach ($b in $payload) { $body.Add([byte]$b) }
  $sum = 0; foreach ($b in $body) { $sum = ($sum + $b) -band 0xFF }
  $out = New-Object System.Collections.Generic.List[byte]
  $out.Add([byte]0x3e)
  foreach ($b in ($body + [byte]$sum)) {
    if ($b -eq 0x3e -or $b -eq 0x3c -or $b -eq 0x3d) { $out.Add([byte]0x3d); $out.Add([byte]($b -band 0xEF)) }
    else { $out.Add([byte]$b) }
  }
  $out.Add([byte]0x3c)
  return $out.ToArray()
}
function Unescape([byte[]]$raw) {
  $res = New-Object System.Collections.Generic.List[byte]
  for ($i = 0; $i -lt $raw.Length; $i++) {
    if ($raw[$i] -eq 0x3d -and ($i + 1) -lt $raw.Length) { $i++; $res.Add([byte]($raw[$i] -bor 0x10)) }
    else { $res.Add($raw[$i]) }
  }
  return $res.ToArray()
}

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Sony WH-1000XM6 Controller" Height="560" Width="580"
        WindowStartupLocation="CenterScreen" ResizeMode="CanMinimize"
        Background="{DynamicResource BgBrush}" FontFamily="Segoe UI, Microsoft YaHei UI" UseLayoutRounding="True">
  <Window.Resources>
    <SolidColorBrush x:Key="BgBrush" Color="#F3F3F3"/>
    <SolidColorBrush x:Key="CardBrush" Color="#FFFFFF"/>
    <SolidColorBrush x:Key="LineBrush" Color="#E4E4E4"/>
    <SolidColorBrush x:Key="TextBrush" Color="#1B1B1B"/>
    <SolidColorBrush x:Key="SubBrush" Color="#616161"/>
    <SolidColorBrush x:Key="MutedBrush" Color="#6B6B6B"/>
    <SolidColorBrush x:Key="BtnBrush" Color="#F0F0F0"/>
    <Style TargetType="Button" x:Key="RdBtn">
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" Background="{TemplateBinding Background}" CornerRadius="8">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"
                                TextBlock.Foreground="{TemplateBinding Foreground}"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bd" Property="Opacity" Value="0.88"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="bd" Property="Opacity" Value="0.35"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Card" TargetType="Border">
      <Setter Property="Background" Value="{DynamicResource CardBrush}"/>
      <Setter Property="CornerRadius" Value="12"/>
      <Setter Property="BorderBrush" Value="{DynamicResource LineBrush}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="16"/>
      <Setter Property="Margin" Value="0,0,0,12"/>
    </Style>
  </Window.Resources>
  <Grid Margin="18">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
    </Grid.RowDefinitions>

    <Border Grid.Row="0" Style="{StaticResource Card}" Padding="14">
      <Grid>
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="Auto"/>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="Auto"/>
          <ColumnDefinition Width="Auto"/>
          <ColumnDefinition Width="Auto"/>
        </Grid.ColumnDefinitions>
        <Ellipse x:Name="Dot" Grid.Column="0" Width="11" Height="11" Fill="#DC2626" VerticalAlignment="Center" Margin="2,0,10,0"/>
        <TextBlock x:Name="ConnText" Grid.Column="1" Text="Belum tersambung" FontSize="14" FontWeight="SemiBold"
                   Foreground="{DynamicResource TextBrush}" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        <Button x:Name="BtnReconnect" Grid.Column="2" Content="Sambung ulang" Style="{StaticResource RdBtn}" Width="104" Height="28"
                Margin="10,0,0,0" Background="#0067C0" Foreground="White" FontSize="12"/>
        <Button x:Name="BtnTheme" Grid.Column="3" Content="Tema: Sistem" Style="{StaticResource RdBtn}" Width="96" Height="28"
                Margin="8,0,0,0" Background="{DynamicResource BtnBrush}" Foreground="{DynamicResource TextBrush}" FontSize="12"
                ToolTip="Klik untuk ganti: Sistem, Terang, Gelap"/>
        <Button x:Name="BtnLang" Grid.Column="4" Content="ID" Style="{StaticResource RdBtn}" Width="36" Height="28"
                Margin="8,0,0,0" Background="{DynamicResource BtnBrush}" Foreground="{DynamicResource TextBrush}" FontSize="12"
                ToolTip="Ganti bahasa / Change language"/>
      </Grid>
    </Border>

    <Border Grid.Row="1" Style="{StaticResource Card}">
      <StackPanel>
        <TextBlock x:Name="LblTitle" Text="Kontrol suara sekitar" FontSize="15" FontWeight="Bold" Foreground="{DynamicResource TextBrush}" Margin="2,0,0,10"/>
        <UniformGrid Columns="3">
          <Button x:Name="BtnNC"  Content="Noise Cancelling"   Style="{StaticResource RdBtn}" Height="34" Margin="3" FontSize="13"
                  Background="{DynamicResource BtnBrush}" Foreground="{DynamicResource TextBrush}" IsEnabled="False"/>
          <Button x:Name="BtnAMB" Content="Ambient" Style="{StaticResource RdBtn}" Height="34" Margin="3" FontSize="13"
                  Background="{DynamicResource BtnBrush}" Foreground="{DynamicResource TextBrush}" IsEnabled="False"/>
          <Button x:Name="BtnOff" Content="Mati"   Style="{StaticResource RdBtn}" Height="34" Margin="3" FontSize="13"
                  Background="{DynamicResource BtnBrush}" Foreground="{DynamicResource TextBrush}" IsEnabled="False"/>
        </UniformGrid>
        <TextBlock x:Name="AsmLabel" Text="Level ambient: --" FontSize="13" Foreground="{DynamicResource SubBrush}" Margin="4,12,0,4"/>
        <Slider x:Name="AsmSlider" Minimum="1" Maximum="20" Value="1" IsSnapToTickEnabled="True" TickFrequency="1"
                IsEnabled="False" Margin="4,0,4,0"/>
        <CheckBox x:Name="ChkFocus" Content="Fokus ke suara orang (hanya di mode Ambient)" FontSize="13"
                  Foreground="{DynamicResource SubBrush}" Margin="4,10,0,0" IsEnabled="False"/>
      </StackPanel>
    </Border>

    <Border Grid.Row="3" Style="{StaticResource Card}" Margin="0" Padding="10">
      <TextBox x:Name="LogBox" Background="Transparent" Foreground="{DynamicResource MutedBrush}" FontFamily="Consolas"
               FontSize="11" IsReadOnly="True" TextWrapping="Wrap" BorderThickness="0"
               VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"/>
    </Border>
  </Grid>
</Window>
"@
# Pisahkan dari grup PowerShell di taskbar
try {
  Add-Type -Namespace SonyPanel -Name Shell -MemberDefinition '[DllImport("shell32.dll", CharSet = CharSet.Unicode)] public static extern int SetCurrentProcessExplicitAppUserModelID(string id); [DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int val, int size);'
  [void][SonyPanel.Shell]::SetCurrentProcessExplicitAppUserModelID('SonyPanel.XM6')
} catch { }
$reader = New-Object System.Xml.XmlNodeReader $xaml
$win = [Windows.Markup.XamlReader]::Load($reader)
# ---------- Ikon jendela + taskbar (gagal pun panel tetap jalan) ----------
$iconB64 = @'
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
'@
try {
  $ms = New-Object System.IO.MemoryStream (,[Convert]::FromBase64String($iconB64))
  $win.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create($ms, [System.Windows.Media.Imaging.BitmapCreateOptions]::None, [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
} catch { }
$ctl = @{}
foreach ($n in 'Dot','ConnText','BtnReconnect','BtnTheme','BtnLang','LblTitle','BtnNC','BtnAMB','BtnOff','AsmLabel','AsmSlider','ChkFocus','LogBox') { $ctl[$n] = $win.FindName($n) }

$script:bc = New-Object System.Windows.Media.BrushConverter
function Brush([string]$hex) { return $script:bc.ConvertFromString($hex) }

# ---------- Bahasa: default ikut Windows (Indonesia -> id, lainnya -> en) ----------
$script:strings = @{
  id = @{
    title = 'Kontrol suara sekitar'
    reconnect = 'Sambung ulang'
    off = 'Mati'
    nc = 'Noise Cancelling'
    amb = 'Ambient'
    level = 'Level ambient: '
    focus = 'Fokus ke suara orang (hanya di mode Ambient)'
    theme = 'Tema: '
    Sistem = 'Sistem'
    Terang = 'Terang'
    Gelap = 'Gelap'
    themeTip = 'Klik untuk ganti: Sistem, Terang, Gelap'
    notConnected = 'Belum tersambung'
    searching = 'Mencari headphone...'
    connected = 'Tersambung: '
    connectFail = 'Gagal menyambung: '
    lost = 'Koneksi terputus'
    hpLost = 'Headphone terputus'
    ready = 'Panel siap, menyambung otomatis...'
    searchLog = 'Mencari headphone Sony yang sudah di-pairing...'
    notFound = 'Headphone tidak ditemukan (pastikan menyala dan tersambung)'
    noReply = 'Headphone tidak membalas perintah'
    ignored = '(Belum tersambung, perintah diabaikan)'
    noState = 'Status belum diterima dari headphone, tunggu dulu'
    sending = 'Mengirim perintah: '
    rfcomm = 'RFCOMM tersambung, mengirim init...'
    initOk = 'Balasan init diterima: protokol Sony v2 cocok'
    initRetry = 'Belum ada balasan init, coba lagi'
    confirmed = 'Dikonfirmasi headphone: '
    levelWord = 'level'
    focusOn = 'fokus suara aktif'
    focusOff = 'fokus suara mati'
    sendFail = 'Gagal mengirim, dianggap terputus: '
  }
  en = @{
    title = 'Ambient sound control'
    reconnect = 'Reconnect'
    off = 'Off'
    nc = 'Noise Cancelling'
    amb = 'Ambient'
    level = 'Ambient level: '
    focus = 'Focus on Voice (Ambient mode only)'
    theme = 'Theme: '
    Sistem = 'System'
    Terang = 'Light'
    Gelap = 'Dark'
    themeTip = 'Click to switch: System, Light, Dark'
    notConnected = 'Not connected'
    searching = 'Looking for headphones...'
    connected = 'Connected: '
    connectFail = 'Could not connect: '
    lost = 'Connection lost'
    hpLost = 'Headphones disconnected'
    ready = 'Panel ready, connecting...'
    searchLog = 'Looking for paired Sony headphones...'
    notFound = 'Headphones not found (make sure they are on and connected)'
    noReply = 'The headphones did not reply to the command'
    ignored = '(Not connected, command ignored)'
    noState = 'No status from the headphones yet, please wait'
    sending = 'Sending command: '
    rfcomm = 'RFCOMM connected, sending init...'
    initOk = 'Init reply received: Sony protocol v2'
    initRetry = 'No init reply yet, retrying'
    confirmed = 'Confirmed by headphones: '
    levelWord = 'level'
    focusOn = 'voice focus on'
    focusOff = 'voice focus off'
    sendFail = 'Sending failed, treated as disconnected: '
  }
}
$script:langFile = Join-Path $env:APPDATA 'SonyPanel\bahasa.txt'
$script:lang = 'en'
$script:connKey = 'notConnected'; $script:connArg = ''
function T([string]$key) { return $script:strings[$script:lang][$key] }
function Read-Lang {
  try {
    $l = [IO.File]::ReadAllText($script:langFile).Trim()
    if ($l -in 'id','en') { return $l }
  } catch { }
  if ([Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName -eq 'id') { return 'id' }
  return 'en'
}
function Resolve-Msg([string]$m) { if ($m -in 'notFound','noReply') { return (T $m) } else { return $m } }
function Set-Lang([string]$l, [bool]$save) {
  $script:lang = $l
  $ctl['BtnLang'].Content = $l.ToUpper()
  $ctl['LblTitle'].Text = T 'title'
  $ctl['BtnReconnect'].Content = T 'reconnect'
  $ctl['BtnNC'].Content = T 'nc'
  $ctl['BtnAMB'].Content = T 'amb'
  $ctl['BtnOff'].Content = T 'off'
  $ctl['ChkFocus'].Content = T 'focus'
  $ctl['BtnTheme'].Content = (T 'theme') + (T $script:themeMode)
  $ctl['BtnTheme'].ToolTip = T 'themeTip'
  $lv = if ($script:asc) { [string][int]$ctl['AsmSlider'].Value } else { '--' }
  $ctl['AsmLabel'].Text = (T 'level') + $lv
  $ctl['ConnText'].Text = (T $script:connKey) + (Resolve-Msg $script:connArg)
  if ($save) {
    try {
      [void][IO.Directory]::CreateDirectory((Split-Path -Parent $script:langFile))
      [IO.File]::WriteAllText($script:langFile, $l)
    } catch { }
  }
}

# ---------- Tema: Sistem (default) / Terang / Gelap ----------
$script:palette = @{
  Terang = @{ BgBrush='#F3F3F3'; CardBrush='#FFFFFF'; LineBrush='#E4E4E4'; TextBrush='#1B1B1B'; SubBrush='#616161'; MutedBrush='#6B6B6B'; BtnBrush='#F0F0F0' }
  Gelap  = @{ BgBrush='#202020'; CardBrush='#2B2B2B'; LineBrush='#3A3A3A'; TextBrush='#F3F3F3'; SubBrush='#C5C5C5'; MutedBrush='#A6A6A6'; BtnBrush='#3D3D3D' }
}
$script:themeFile = Join-Path $env:APPDATA 'SonyPanel\tema.txt'
$script:themeMode = 'Sistem'
$script:themeShown = ''
$script:themeTick = 0
function Get-SystemTheme {
  try {
    $v = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name AppsUseLightTheme -ErrorAction Stop
    if ($v.AppsUseLightTheme -eq 0) { return 'Gelap' }
  } catch { }
  return 'Terang'
}
function Update-TitleBar {
  try {
    $hwnd = (New-Object System.Windows.Interop.WindowInteropHelper $win).Handle
    if ($hwnd -eq [IntPtr]::Zero) { return }
    $dark = [int]($script:themeShown -eq 'Gelap')
    [void][SonyPanel.Shell]::DwmSetWindowAttribute($hwnd, 20, [ref]$dark, 4)
  } catch { }
}
function Update-Theme {
  $t = if ($script:themeMode -eq 'Sistem') { Get-SystemTheme } else { $script:themeMode }
  if ($t -eq $script:themeShown) { return }
  $script:themeShown = $t
  foreach ($k in $script:palette[$t].Keys) {
    $win.Resources[$k] = [System.Windows.Media.SolidColorBrush](Brush $script:palette[$t][$k])
  }
  Update-TitleBar
}
function Set-ThemeMode([string]$mode, [bool]$save) {
  $script:themeMode = $mode
  $ctl['BtnTheme'].Content = (T 'theme') + (T $mode)
  Update-Theme
  if ($save) {
    try {
      [void][IO.Directory]::CreateDirectory((Split-Path -Parent $script:themeFile))
      [IO.File]::WriteAllText($script:themeFile, $mode)
    } catch { }
  }
}
function Read-ThemeMode {
  try {
    $m = [IO.File]::ReadAllText($script:themeFile).Trim()
    if ($m -in 'Sistem','Terang','Gelap') { return $m }
  } catch { }
  return 'Sistem'
}

function Add-Log([string]$line) {
  $ctl['LogBox'].AppendText("[$(Get-Date -Format 'HH:mm:ss')] $($line.TrimEnd())`r`n")
  $ctl['LogBox'].ScrollToEnd()
}

$script:queue = [System.Collections.ArrayList]::Synchronized((New-Object System.Collections.ArrayList))
$script:txQueue = [System.Collections.ArrayList]::Synchronized((New-Object System.Collections.ArrayList))
$script:flags = [hashtable]::Synchronized(@{ Stop = $false })
$script:writer = $null; $script:reader = $null; $script:socket = $null
$script:listener = $null; $script:listenerPs = $null
$script:connector = $null; $script:connectorPs = $null; $script:cx = $null
$script:asc = $null
$script:initOk = $false
$script:suppressSlider = $false

function Set-Connected([bool]$on, [string]$key, [string]$arg = '') {
  $script:connKey = $key; $script:connArg = $arg
  $msg = (T $key) + (Resolve-Msg $arg)
  if ($on) {
    $ctl['Dot'].Fill = Brush '#16A34A'
    $ctl['ConnText'].Text = $msg
    $ctl['ConnText'].SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, 'TextBrush')
  } else {
    $ctl['Dot'].Fill = Brush '#DC2626'
    $ctl['ConnText'].Text = $msg
    $ctl['ConnText'].SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, 'MutedBrush')
    foreach ($n in 'BtnNC','BtnAMB','BtnOff','AsmSlider','ChkFocus') { $ctl[$n].IsEnabled = $false }
  }
}

$listenerScript = {
  param($readerObj, $writerObj, $queue, $flags, $dllPath, $txQueue)
  [void][Reflection.Assembly]::LoadFrom($dllPath)
  function NF([byte]$type, [byte]$seq, [byte[]]$payload) {
    $body = New-Object System.Collections.Generic.List[byte]
    $body.Add($type); $body.Add($seq)
    $len = $payload.Length
    $body.Add([byte](($len -shr 24) -band 0xFF)); $body.Add([byte](($len -shr 16) -band 0xFF))
    $body.Add([byte](($len -shr 8) -band 0xFF));  $body.Add([byte]($len -band 0xFF))
    foreach ($b in $payload) { $body.Add([byte]$b) }
    $sum = 0; foreach ($b in $body) { $sum = ($sum + $b) -band 0xFF }
    $out = New-Object System.Collections.Generic.List[byte]
    $out.Add([byte]0x3e)
    foreach ($b in ($body + [byte]$sum)) {
      if ($b -eq 0x3e -or $b -eq 0x3c -or $b -eq 0x3d) { $out.Add([byte]0x3d); $out.Add([byte]($b -band 0xEF)) }
      else { $out.Add([byte]$b) }
    }
    $out.Add([byte]0x3c)
    return $out.ToArray()
  }
  function UE([byte[]]$raw) {
    $res = New-Object System.Collections.Generic.List[byte]
    for ($i = 0; $i -lt $raw.Length; $i++) {
      if ($raw[$i] -eq 0x3d -and ($i + 1) -lt $raw.Length) { $i++; $res.Add([byte]($raw[$i] -bor 0x10)) }
      else { $res.Add($raw[$i]) }
    }
    return $res.ToArray()
  }
  $rxbuf = New-Object System.Collections.Generic.List[byte]
  $txSeq = 0; $inflight = $null; $sentAt = [DateTime]::UtcNow; $tries = 0
  while (-not $flags['Stop']) {
    # Satu perintah dalam satu waktu: tunggu ACK, kirim ulang maksimal 3x
    if ($null -ne $inflight -and ([DateTime]::UtcNow - $sentAt).TotalMilliseconds -gt 1500) {
      if ($tries -ge 3) {
        $queue.Add(@{kind='log'; msg='noReply'}) | Out-Null
        $inflight = $null
      } else { $tries++; $sentAt = [DateTime]::UtcNow; $resend = $true }
    } else { $resend = $false }
    if ($null -eq $inflight -and $txQueue.Count -gt 0) {
      $inflight = [byte[]]$txQueue[0].payload
      $txQueue.RemoveAt(0)
      $tries = 1; $sentAt = [DateTime]::UtcNow; $resend = $true
    }
    if ($resend -and $null -ne $inflight) {
      try { [void][BtStream]::Write($writerObj, [byte[]](NF 0x0c ([byte]$txSeq) $inflight)) }
      catch { $queue.Add(@{kind='sendfail'; msg=$_.Exception.Message}) | Out-Null; break }
    }
    try { $chunk = [BtStream]::ReadPoll($readerObj, 100) } catch { $queue.Add(@{kind='closed'; msg=$_.Exception.Message}) | Out-Null; break }
    if ($null -eq $chunk) { continue }
    foreach ($b in $chunk) { $rxbuf.Add([byte]$b) }
    while ($true) {
      $start = -1
      for ($i = 0; $i -lt $rxbuf.Count; $i++) { if ($rxbuf[$i] -eq 0x3e) { $start = $i; break } }
      if ($start -lt 0) { if ($rxbuf.Count -gt 0) { $rxbuf.Clear() }; break }
      if ($start -gt 0) { $rxbuf.RemoveRange(0, $start) }
      $end = -1
      for ($i = 1; $i -lt $rxbuf.Count; $i++) { if ($rxbuf[$i] -eq 0x3c) { $end = $i; break } }
      if ($end -lt 0) { break }
      $raw = New-Object byte[] ($end + 1)
      $rxbuf.CopyTo(0, $raw, 0, $end + 1)
      $rxbuf.RemoveRange(0, $end + 1)
      try {
        $msg = UE $raw[1..($raw.Length - 2)]
        if ($msg.Length -lt 7) { continue }
        $type = $msg[0]; $seq = $msg[1]
        $plen = ([uint32]$msg[2] -shl 24) -bor ([uint32]$msg[3] -shl 16) -bor ([uint32]$msg[4] -shl 8) -bor [uint32]$msg[5]
        if ($msg.Length -lt (7 + $plen)) { continue }
        if ($plen -gt 0) { $payload = $msg[6..(5 + $plen)] } else { $payload = @() }
        if ($type -eq 0x01) {
          $txSeq = [int]$seq; $inflight = $null
        } else {
          try { [void][BtStream]::Write($writerObj, [byte[]](NF 0x01 ([byte](1 - $seq)) @())) } catch { }
          if ($type -eq 0x0c -and $plen -ge 4 -and $payload[0] -eq 0x01) {
            $queue.Add(@{kind='init'}) | Out-Null
          }
          elseif ($type -eq 0x0c -and $plen -ge 9 -and ($payload[0] -eq 0x67 -or $payload[0] -eq 0x69) -and $payload[1] -eq 0x19) {
            $queue.Add(@{kind='asc'; payload=[byte[]]$payload}) | Out-Null
          }
        }
      } catch { }
    }
  }
}

$connectScript = {
  param($queue, $cx, $dllPath, $sppUuid)
  [void][System.Reflection.Assembly]::LoadFrom($dllPath)
  function CWait($op, [type]$retType, [int]$ms = 15000) {
    $m = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
      $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and
      $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
    $t = $m.MakeGenericMethod($retType).Invoke($null, @($op))
    if (-not $t.Wait($ms)) { throw "WinRT timeout: $($op.GetType().Name)" }
    return $t.Result
  }
  function CWaitAction($action, [int]$ms = 15000) {
    $m = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
      $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and
      $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncAction' })[0]
    $t = $m.Invoke($null, @($action))
    if (-not $t.Wait($ms)) { throw "WinRT timeout: $($action.GetType().Name)" }
  }
  try {
    $selector = [Windows.Devices.Bluetooth.BluetoothDevice]::GetDeviceSelectorFromPairingState($true)
    $props = [string[]]@('System.ItemNameDisplay', 'System.Devices.Aep.DeviceAddress')
    $devInfos = CWait ([Windows.Devices.Enumeration.DeviceInformation]::FindAllAsync($selector, $props)) ([Windows.Devices.Enumeration.DeviceInformationCollection]) 15000
    if ($cx['Cancelled']) { return }
    $sid = [Windows.Devices.Bluetooth.Rfcomm.RfcommServiceId]::FromUuid($sppUuid)
    $target = $null; $targetName = ''
    foreach ($di in $devInfos) {
      if ($cx['Cancelled']) { return }
      $addrStr = [string]$di.Properties['System.Devices.Aep.DeviceAddress']
      if (-not $addrStr -or $addrStr -notmatch '^[0-9a-fA-F:]+$') {
        if ($di.Id -match '([0-9a-fA-F]{2}(?::[0-9a-fA-F]{2}){5})\s*$') { $addrStr = $Matches[1] }
      }
      if (-not $addrStr) { continue }
      $addr = [UInt64]::Parse(($addrStr -replace ':', ''), [System.Globalization.NumberStyles]::HexNumber)
      try {
        $bt = CWait ([Windows.Devices.Bluetooth.BluetoothDevice]::FromBluetoothAddressAsync($addr)) ([Windows.Devices.Bluetooth.BluetoothDevice]) 8000
        if (-not $bt) { continue }
        $svcResult = CWait ($bt.GetRfcommServicesForIdAsync($sid)) ([Windows.Devices.Bluetooth.Rfcomm.RfcommDeviceServicesResult]) 10000
        if ($svcResult.Services.Count -gt 0) { $target = $svcResult.Services[0]; $targetName = [string]$bt.Name; break }
      } catch { }
    }
    if ($cx['Cancelled']) { return }
    if (-not $target) { $queue.Add(@{kind='connectfail'; msg='notFound'}) | Out-Null; return }
    if ($cx['Cancelled']) { return }
    $socket = New-Object Windows.Networking.Sockets.StreamSocket
    CWaitAction ($socket.ConnectAsync($target.ConnectionHostName, $target.ServiceId.AsString())) 12000
    if ($cx['Cancelled']) { try { [BtStream]::CloseSocket($socket) } catch {}; return }
    $writer = [BtStream]::MakeWriter($socket)
    $reader = [BtStream]::MakeReader($socket)
    $queue.Add(@{kind='connected'; socket=$socket; writer=$writer; reader=$reader; name=$targetName}) | Out-Null
  } catch {
    $queue.Add(@{kind='connectfail'; msg=$_.Exception.Message}) | Out-Null
  }
}
function Stop-Listener {
  if ($script:listenerPs) {
    $script:flags['Stop'] = $true
    try { [void]$script:listenerPs.BeginStop($null, $null) } catch { }
    $script:listenerPs = $null; $script:listener = $null
    $script:flags = [hashtable]::Synchronized(@{ Stop = $false })
  }
}
function Stop-Connector {
  if ($script:connectorPs) {
    try { [void]$script:connectorPs.BeginStop($null, $null) } catch { }
    $script:connectorPs = $null; $script:connector = $null
  }
}
function Disconnect-Bt {
  Stop-Listener
  if ($script:cx) { $script:cx['Cancelled'] = $true }
  Stop-Connector
  if ($script:reader) { try { [BtStream]::CloseReader($script:reader) } catch {} ; $script:reader = $null }
  if ($script:writer) { try { [BtStream]::CloseWriter($script:writer) } catch {} ; $script:writer = $null }
  if ($script:socket) { try { [BtStream]::CloseSocket($script:socket) } catch {} ; $script:socket = $null }
  $script:txQueue.Clear(); $script:queue.Clear()
  $script:initOk = $false; $script:asc = $null
}
function Connect-Bt {
  Disconnect-Bt
  Set-Connected $false 'searching'
  Add-Log (T 'searchLog')
  $script:cx = [hashtable]::Synchronized(@{ Cancelled = $false })
  $script:connector = [runspacefactory]::CreateRunspace()
  $script:connector.Open()
  $script:connectorPs = [powershell]::Create()
  $script:connectorPs.Runspace = $script:connector
  [void]$script:connectorPs.AddScript($connectScript).AddArgument($script:queue).AddArgument($script:cx).AddArgument($dllFile).AddArgument($SPP_UUID)
  [void]$script:connectorPs.BeginInvoke()
}
function Send-Raw([byte[]]$payload) {
  if (-not $script:socket) { Add-Log (T 'ignored'); return }
  $script:txQueue.Add(@{ payload = [byte[]]$payload }) | Out-Null
}

function Set-ModeUi([string]$mode) {
  foreach ($b in 'BtnNC','BtnAMB','BtnOff') {
    $ctl[$b].SetResourceReference([Windows.Controls.Control]::BackgroundProperty, 'BtnBrush')
    $ctl[$b].SetResourceReference([Windows.Controls.Control]::ForegroundProperty, 'TextBrush')
  }
  $active = switch ($mode) { 'nc' { 'BtnNC' } 'amb' { 'BtnAMB' } 'off' { 'BtnOff' } }
  if ($active) { $ctl[$active].Background = Brush '#0067C0'; $ctl[$active].Foreground = Brush 'White' }
}
# Layout XM6: [68, 19, 01, nyala, mode(0 NC / 1 ambient), fokus suara, level 1-20, auto, sensitivitas]
function Copy-Asc {
  $set = New-Object byte[] 9
  for ($i = 0; $i -lt 9; $i++) { $set[$i] = [byte]$script:asc[$i] }
  $set[0] = 0x68; $set[1] = 0x19; $set[2] = 0x01
  if ($set[6] -lt 1) { $set[6] = 1 }
  if ($set[6] -gt 20) { $set[6] = 20 }
  return ,$set
}
function Op-Ambient([string]$mode) {
  if (-not $script:asc) { Add-Log (T 'noState'); return }
  $set = Copy-Asc
  switch ($mode) {
    'nc'  { $set[3] = 0x01; $set[4] = 0x00 }
    'amb' { $set[3] = 0x01; $set[4] = 0x01 }
    'off' { $set[3] = 0x00 }
  }
  Send-Raw $set
  Add-Log ((T 'sending') + (T $mode))
}
function Op-Level([int]$level) {
  if (-not $script:asc) { return }
  $set = Copy-Asc
  $set[3] = 0x01; $set[4] = 0x01
  $set[6] = [byte]$level
  Send-Raw $set
}
function Op-Focus([bool]$on) {
  if (-not $script:asc) { return }
  $set = Copy-Asc
  $set[5] = if ($on) { 0x01 } else { 0x00 }
  Send-Raw $set
}

$ctl['BtnReconnect'].Add_Click({
  try { Connect-Bt } catch { Set-Connected $false 'connectFail' $_.Exception.Message; Add-Log ((T 'connectFail') + $_.Exception.Message) }
})
$ctl['BtnTheme'].Add_Click({
  $next = switch ($script:themeMode) { 'Sistem' { 'Terang' } 'Terang' { 'Gelap' } default { 'Sistem' } }
  Set-ThemeMode $next $true
})
$ctl['BtnLang'].Add_Click({ Set-Lang $(if ($script:lang -eq 'id') { 'en' } else { 'id' }) $true })
$win.Add_SourceInitialized({ Update-TitleBar })
$ctl['BtnNC'].Add_Click({ Op-Ambient 'nc' })
$ctl['BtnAMB'].Add_Click({ Op-Ambient 'amb' })
$ctl['BtnOff'].Add_Click({ Op-Ambient 'off' })
$ctl['ChkFocus'].Add_Click({
  Op-Focus ([bool]$ctl['ChkFocus'].IsChecked)
})
$script:levelTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:levelTimer.Interval = [TimeSpan]::FromMilliseconds(350)
$script:levelTimer.Add_Tick({
  $script:levelTimer.Stop()
  Op-Level ([int]$ctl['AsmSlider'].Value)
})
$ctl['AsmSlider'].Add_ValueChanged({
  $ctl['AsmLabel'].Text = (T 'level') + [int]$ctl['AsmSlider'].Value
  if ($script:suppressSlider) { $script:levelTimer.Stop(); return }
  $script:levelTimer.Stop()
  $script:levelTimer.Start()
})

$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(250)
$timer.Add_Tick({
  # Ikuti perubahan tema Windows (dicek tiap 2 detik)
  $script:themeTick++
  if ($script:themeTick -ge 8) { $script:themeTick = 0; if ($script:themeMode -eq 'Sistem') { Update-Theme } }
  if ($script:socket -and -not $script:initOk -and $script:initTries -lt 3 -and
      ([DateTime]::UtcNow - $script:lastInitAt).TotalMilliseconds -gt 2500) {
    $script:initTries++
    $script:lastInitAt = [DateTime]::UtcNow
    Add-Log "$(T 'initRetry') ($script:initTries/3)..."
    Send-Raw ([byte[]]@(0x00, 0x00))
  }
  while ($script:queue.Count -gt 0) {
    $ev = $script:queue[0]; try { $script:queue.RemoveAt(0) } catch { break }
    switch ($ev.kind) {
      'init' {
        if (-not $script:initOk) {
          $script:initOk = $true
          Add-Log (T 'initOk')
          Send-Raw ([byte[]]@(0x66, 0x19))
        }
      }
      'asc' {
        $script:asc = $ev.payload
        $p = $ev.payload
        $modeKey = if ($p[3] -eq 0x00) { 'off' } elseif ($p[4] -eq 0x00) { 'nc' } else { 'amb' }
        $focus = ($p[5] -eq 0x01)
        $lv = [int]$p[6]
        foreach ($n in 'BtnNC','BtnAMB','BtnOff','AsmSlider','ChkFocus') { $ctl[$n].IsEnabled = $true }
        $ctl['AsmLabel'].Text = (T 'level') + $lv
        $script:suppressSlider = $true
        if ([int]$ctl['AsmSlider'].Value -ne $lv) { $ctl['AsmSlider'].Value = $lv }
        $script:suppressSlider = $false
        $ctl['ChkFocus'].IsChecked = $focus
        Set-ModeUi $modeKey
        $focusTxt = if ($focus) { T 'focusOn' } else { T 'focusOff' }
        Add-Log "$(T 'confirmed')$(T $modeKey), $(T 'levelWord') $lv, $focusTxt"
      }
      'log' { Add-Log (Resolve-Msg $ev.msg) }
      'connected' {
        $script:socket = $ev.socket; $script:writer = $ev.writer; $script:reader = $ev.reader
        $script:listener = [runspacefactory]::CreateRunspace()
        $script:listener.Open()
        $script:listenerPs = [powershell]::Create()
        $script:listenerPs.Runspace = $script:listener
        [void]$script:listenerPs.AddScript($listenerScript).AddArgument($script:reader).AddArgument($script:writer).AddArgument($script:queue).AddArgument($script:flags).AddArgument($dllFile).AddArgument($script:txQueue)
        [void]$script:listenerPs.BeginInvoke()
        Set-Connected $true 'connected' $ev.name
        Add-Log (T 'rfcomm')
        $script:initOk = $false
        $script:initTries = 1
        $script:lastInitAt = [DateTime]::UtcNow
        Send-Raw ([byte[]]@(0x00, 0x00))
      }
      'connectfail' {
        Add-Log ((T 'connectFail') + (Resolve-Msg $ev.msg))
        Disconnect-Bt
        Set-Connected $false 'connectFail' $ev.msg
      }
      'sendfail' {
        Add-Log ((T 'sendFail') + $ev.msg)
        Disconnect-Bt
        Set-Connected $false 'lost'
      }
      'closed' {
        Add-Log "$(T 'hpLost') ($($ev.msg))"
        Disconnect-Bt
        Set-Connected $false 'hpLost'
      }
    }
  }
})

$win.Add_Closing({ Disconnect-Bt })
$win.Add_Loaded({ try { Connect-Bt } catch { Set-Connected $false 'connectFail' $_.Exception.Message; Add-Log ((T 'connectFail') + $_.Exception.Message) } })
Set-ThemeMode (Read-ThemeMode) $false
Set-Lang (Read-Lang) $false
Set-Connected $false 'notConnected'
Add-Log (T 'ready')
$timer.Start()
[void]$win.ShowDialog()
