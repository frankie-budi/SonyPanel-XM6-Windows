<img src="icon.png" width="96" alt="Headphone icon">

# SonyPanel XM6 for Windows

An unofficial Windows panel for the Sony WH-1000XM6: noise cancelling, ambient sound and Focus on Voice, without the phone app. It is a single PowerShell script. No driver, no installer, no admin rights.

[Bahasa Indonesia](#bahasa-indonesia)

<p>
  <img src="screenshots/light-en.png" width="380" alt="Panel in light mode, connected to a WH-1000XM6 with Noise Cancelling selected">
  <img src="screenshots/dark-en.png" width="380" alt="The same panel in dark mode">
</p>

> Not affiliated with, endorsed by or supported by Sony. Use at your own risk.

## Features

- Switch between Noise Cancelling, Ambient and Off
- Ambient level 1 to 20, and Focus on Voice
- A button only turns blue after the headphones confirm the change
- System, light and dark themes. System is the default, and your choice is remembered
- English and Indonesian interface. It follows your Windows language at first; click **EN** or **ID** at the top right to switch

## Requirements

- Windows with Windows PowerShell 5.1 (developed on Windows 11)
- A WH-1000XM6 paired and connected over Bluetooth

It has been tried on one WH-1000XM6. Other models are untested.

## Run

Download `SonyPanel-XM6.ps1`, open PowerShell in its folder, then run:

```powershell
powershell.exe -STA -NoProfile -ExecutionPolicy Bypass -File .\SonyPanel-XM6.ps1
```

`-ExecutionPolicy Bypass` applies to this one process only. Read the script before you run it.

### Desktop shortcut

Create a shortcut with this target (change the path to yours), then choose `headphone.ico` under **Properties > Change Icon**:

```
powershell.exe -STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\SonyPanel\SonyPanel-XM6.ps1"
```

## Troubleshooting

- **It does not connect:** connect the headphones in Windows, close Sound Connect on your phone, then click *Reconnect*.
- **"Bluetooth Peripheral Device" under Other devices in Device Manager:** these are headphone services that have no Windows driver. This panel does not remove them. Keep the one containing `956C7B26` enabled, because the panel uses it.
- **It opens in Notepad:** the shortcut points at the `.ps1` file directly. Use the target above.

A firmware update may break the panel.

## How it works

The panel opens Sony's RFCOMM service `956C7B26-D49A-4BA8-B03F-B17D393CB6E2` with built-in Windows Bluetooth APIs. The XM6 uses noise control sub-type `0x19`, where the XM5 uses `0x17`. Commands go out one at a time, each waiting for an acknowledgement.

It makes no internet connections. It writes a small compiled helper to `%TEMP%` and your theme and language choices to `%APPDATA%\SonyPanel`.

Speak-to-Chat is left out on purpose: its command shares an opcode with factory reset.

## What's new

**1.1.0:** added an English interface, with an EN / ID button to switch language. See the [changelog](CHANGELOG.md).

## Credits

- Based on [SonyXM5Panel](https://github.com/pachellber-marine/SonyXM5Panel) by pachellber-marine (MIT)
- XM6 protocol details learned from the documentation of [Hush](https://github.com/ismoilovdevml/hush) and [XMBridge](https://github.com/AndyWW214434/XMBridge). No code was copied from them
- The XM6 adaptation was written with help from Claude (AI)

## License

[MIT](LICENSE)

---

## Bahasa Indonesia

Panel Windows tidak resmi untuk Sony WH-1000XM6: noise cancelling, ambient sound, dan fokus suara, tanpa aplikasi HP. Isinya satu skrip PowerShell. Tidak perlu driver, instalasi, atau hak admin.

<p>
  <img src="screenshots/light-id.png" width="380" alt="Panel mode terang, tersambung ke WH-1000XM6 dengan Noise Cancelling aktif">
  <img src="screenshots/dark-id.png" width="380" alt="Panel yang sama dalam mode gelap">
</p>

> Tidak berafiliasi dengan Sony. Risiko pemakaian ditanggung sendiri.

### Fitur

- Ganti mode Noise Cancelling, Ambient, dan Mati
- Level ambient 1 sampai 20, dan fokus ke suara orang
- Tombol baru menjadi biru setelah headphone mengonfirmasi
- Tema Sistem (default), Terang, dan Gelap. Pilihanmu diingat
- Bahasa Indonesia dan Inggris. Awalnya mengikuti bahasa Windows; klik **ID** atau **EN** di kanan atas untuk mengganti

### Cara pakai

Pastikan headphone sudah di-pairing dan tersambung ke Windows. Unduh `SonyPanel-XM6.ps1`, buka PowerShell di foldernya, lalu jalankan:

```powershell
powershell.exe -STA -NoProfile -ExecutionPolicy Bypass -File .\SonyPanel-XM6.ps1
```

Untuk shortcut di desktop, pakai Target ini (sesuaikan path-nya), lalu pilih `headphone.ico` lewat **Properties > Change Icon**:

```
powershell.exe -STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\SonyPanel\SonyPanel-XM6.ps1"
```

### Yang baru

**1.1.0:** menambahkan tampilan bahasa Inggris, dengan tombol EN / ID untuk mengganti bahasa. Lihat [changelog](CHANGELOG.md).

### Kalau bermasalah

- **Tidak tersambung:** sambungkan headphone di Windows, tutup Sound Connect di HP, lalu klik *Sambung ulang*.
- **Ada "Bluetooth Peripheral Device" di Device Manager:** itu layanan headphone yang tidak punya driver Windows. Panel ini tidak menghilangkannya. Entri berkode `956C7B26` jangan dinonaktifkan, karena dipakai panel ini.
- **Kebuka di Notepad:** shortcut-nya menunjuk langsung ke file `.ps1`. Pakai Target di atas.

Baru dicoba di satu unit WH-1000XM6. Update firmware bisa membuat panel ini tidak berfungsi.
