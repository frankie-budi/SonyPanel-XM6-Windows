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
3. Put `SonyPanel-XM6.ps1`, `headphone.ico` and `Create-Shortcut.cmd` together in any folder you will keep.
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

There are two ways. If one does not work, try the other. Your folder can be anywhere.

### Option 1: automatic

1. Double-click `Create-Shortcut.cmd` in the folder that holds `SonyPanel-XM6.ps1`.
2. If Windows warns about a downloaded file, choose **More info > Run anyway**.
3. A **Sony XM6** shortcut with its icon appears on your desktop. It replaces an older shortcut of the same name.

### Option 2: manual

1. In File Explorer, right-click `SonyPanel-XM6.ps1` and choose **Copy as path**. On Windows 10, hold **Shift** while you right-click.
2. Right-click the desktop and choose **New > Shortcut**.
3. Paste this as the location, then replace `"PATH"` with the path you copied. The copied path already has quotation marks, so keep only one pair:

```
powershell.exe -STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "PATH"
```

4. Click **Next**, name it `Sony XM6`, then click **Finish**.
5. Right-click the shortcut and choose **Properties > Change Icon > Browse**, pick `headphone.ico`, then click **OK** and **Apply**.

If you move or rename the folder later, create the shortcut again.

## Troubleshooting

- **It does not connect:** connect the headphones in Windows, close Sound Connect on your phone, then click *Reconnect*.
- **"Bluetooth Peripheral Device" under Other devices in Device Manager:** these are headphone services that have no Windows driver. This panel does not remove them. Keep the one containing `956C7B26` enabled, because the panel uses it.
- **It opens in Notepad:** the shortcut points at the `.ps1` file directly. Delete it and create a new one with either way under [Desktop shortcut](#desktop-shortcut).

A firmware update may break the panel.

## How it works

The panel opens Sony's RFCOMM service `956C7B26-D49A-4BA8-B03F-B17D393CB6E2` with built-in Windows Bluetooth APIs. The XM6 uses noise control sub-type `0x19`, where the XM5 uses `0x17`. Commands go out one at a time, each waiting for an acknowledgement.

It makes no internet connections. It writes a small compiled helper to `%TEMP%` and your theme and language choices to `%APPDATA%\SonyPanel`.

Speak-to-Chat is left out on purpose: its command shares an opcode with factory reset.

## What's new

**1.2.0:** added `Create-Shortcut.cmd`, which makes the desktop shortcut for you from any folder. See the [changelog](CHANGELOG.md).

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
3. Taruh `SonyPanel-XM6.ps1`, `headphone.ico`, dan `Create-Shortcut.cmd` bersama di folder tetap mana pun.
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

Ada dua cara. Kalau salah satunya gagal, coba yang satunya. Foldernya boleh di mana saja.

**Cara 1: otomatis**

1. Klik dua kali `Create-Shortcut.cmd` di folder yang berisi `SonyPanel-XM6.ps1`.
2. Kalau Windows memberi peringatan karena filenya hasil unduhan, pilih **More info > Run anyway**.
3. Shortcut **Sony XM6** beserta ikonnya muncul di desktop. Shortcut lama dengan nama yang sama akan diganti.

**Cara 2: manual**

1. Di File Explorer, klik kanan `SonyPanel-XM6.ps1`, lalu pilih **Copy as path**. Di Windows 10, tahan **Shift** saat klik kanan.
2. Klik kanan di desktop, pilih **New > Shortcut**.
3. Tempel baris ini sebagai lokasinya, lalu ganti `"PATH"` dengan path yang tadi disalin. Path itu sudah punya tanda kutip, jadi cukup satu pasang saja:

```
powershell.exe -STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "PATH"
```

4. Klik **Next**, beri nama `Sony XM6`, lalu klik **Finish**.
5. Klik kanan shortcut-nya, pilih **Properties > Change Icon > Browse**, pilih `headphone.ico`, lalu klik **OK** dan **Apply**.

Kalau foldernya dipindah atau diganti nama, buat ulang shortcut-nya.

### Yang baru

**1.2.0:** menambahkan `Create-Shortcut.cmd`, yang membuat shortcut desktop otomatis dari folder mana pun. Lihat [changelog](CHANGELOG.md).

### Kalau bermasalah

- **Tidak tersambung:** sambungkan headphone di Windows, tutup Sound Connect di HP, lalu klik *Sambung ulang*.
- **Ada "Bluetooth Peripheral Device" di Device Manager:** itu layanan headphone yang tidak punya driver Windows. Panel ini tidak menghilangkannya. Entri berkode `956C7B26` jangan dinonaktifkan, karena dipakai panel ini.
- **Kebuka di Notepad:** shortcut-nya menunjuk langsung ke file `.ps1`. Hapus, lalu buat yang baru dengan salah satu cara di bagian [Shortcut di desktop](#shortcut-di-desktop).

Baru dicoba di satu unit WH-1000XM6. Update firmware bisa membuat panel ini tidak berfungsi.
