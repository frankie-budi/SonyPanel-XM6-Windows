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

1. Pair the WH-1000XM6 with Windows and make sure it is connected.
2. On this page, click **Code > Download ZIP** and extract it.
3. Put `SonyPanel-XM6.ps1` and `headphone.ico` in a folder you will keep, for example `C:\SonyPanel`.
4. Open that folder in File Explorer, type `powershell` in the address bar and press **Enter**.
5. Paste this command and press **Enter**:

```powershell
powershell.exe -STA -NoProfile -ExecutionPolicy Bypass -File .\SonyPanel-XM6.ps1
```

`-ExecutionPolicy Bypass` applies to this one process only. Read the script before you run it.

## Use the panel

Wait for the green dot, which means the headphones are connected.

| Control | What it does |
|---|---|
| **Noise Cancelling / Ambient / Off** | Changes the mode. The button turns blue once the headphones confirm |
| **Ambient level** | Sets how much outside sound you hear, 1 to 20. Moving it switches to Ambient |
| **Focus on Voice** | Lets voices through more clearly in Ambient mode |
| **Reconnect** | Looks for the headphones again |
| **Theme** | Cycles through System, Light and Dark |
| **EN / ID** | Switches the language |

## Desktop shortcut

Do this once, then open the panel with a double-click.

1. Right-click the desktop and choose **New > Shortcut**.
2. Paste this as the location. If your folder is different, change the path and keep the quotation marks:

```
powershell.exe -STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\SonyPanel\SonyPanel-XM6.ps1"
```

3. Click **Next**, name it `Sony XM6`, then click **Finish**.
4. Right-click the shortcut and choose **Properties > Change Icon > Browse**, then pick `headphone.ico`.
5. Click **OK**, then **Apply**.

If you move or rename the folder later, update the path under **Properties > Target**.

## Troubleshooting

- **It does not connect:** connect the headphones in Windows, close Sound Connect on your phone, then click *Reconnect*.
- **"Bluetooth Peripheral Device" under Other devices in Device Manager:** these are headphone services that have no Windows driver. This panel does not remove them. Keep the one containing `956C7B26` enabled, because the panel uses it.
- **It opens in Notepad:** the shortcut points at the `.ps1` file directly. Open **Properties** and replace the whole **Target** with the line from [Desktop shortcut](#desktop-shortcut).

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

### Cara menjalankan

1. Pairing WH-1000XM6 dengan Windows, dan pastikan sudah tersambung.
2. Di halaman ini, klik **Code > Download ZIP**, lalu ekstrak.
3. Taruh `SonyPanel-XM6.ps1` dan `headphone.ico` di folder tetap, misalnya `C:\SonyPanel`.
4. Buka folder itu di File Explorer, ketik `powershell` di address bar, lalu tekan **Enter**.
5. Tempel perintah ini, lalu tekan **Enter**:

```powershell
powershell.exe -STA -NoProfile -ExecutionPolicy Bypass -File .\SonyPanel-XM6.ps1
```

`-ExecutionPolicy Bypass` hanya berlaku untuk proses ini saja. Baca dulu skripnya sebelum dijalankan.

### Cara memakai panel

Tunggu titik hijau, artinya headphone sudah tersambung.

| Kontrol | Fungsi |
|---|---|
| **Noise Cancelling / Ambient / Mati** | Mengganti mode. Tombol menjadi biru setelah headphone mengonfirmasi |
| **Level ambient** | Mengatur seberapa banyak suara luar yang terdengar, 1 sampai 20. Menggesernya memindahkan ke mode Ambient |
| **Fokus ke suara orang** | Membuat suara orang lebih jelas di mode Ambient |
| **Sambung ulang** | Mencari headphone lagi |
| **Tema** | Berganti antara Sistem, Terang, dan Gelap |
| **ID / EN** | Mengganti bahasa |

### Shortcut di desktop

Cukup sekali, setelah itu panel bisa dibuka dengan klik dua kali.

1. Klik kanan di desktop, pilih **New > Shortcut**.
2. Tempel baris ini sebagai lokasinya. Kalau foldermu berbeda, ganti path-nya dan jangan hapus tanda kutipnya:

```
powershell.exe -STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\SonyPanel\SonyPanel-XM6.ps1"
```

3. Klik **Next**, beri nama `Sony XM6`, lalu klik **Finish**.
4. Klik kanan shortcut-nya, pilih **Properties > Change Icon > Browse**, lalu pilih `headphone.ico`.
5. Klik **OK**, lalu **Apply**.

Kalau foldernya dipindah atau diganti nama, perbarui path-nya di **Properties > Target**.

### Yang baru

**1.1.0:** menambahkan tampilan bahasa Inggris, dengan tombol EN / ID untuk mengganti bahasa. Lihat [changelog](CHANGELOG.md).

### Kalau bermasalah

- **Tidak tersambung:** sambungkan headphone di Windows, tutup Sound Connect di HP, lalu klik *Sambung ulang*.
- **Ada "Bluetooth Peripheral Device" di Device Manager:** itu layanan headphone yang tidak punya driver Windows. Panel ini tidak menghilangkannya. Entri berkode `956C7B26` jangan dinonaktifkan, karena dipakai panel ini.
- **Kebuka di Notepad:** shortcut-nya menunjuk langsung ke file `.ps1`. Buka **Properties**, lalu ganti seluruh isi **Target** dengan baris dari bagian [Shortcut di desktop](#shortcut-di-desktop).

Baru dicoba di satu unit WH-1000XM6. Update firmware bisa membuat panel ini tidak berfungsi.
