# Custify

Setup **Spotify Desktop + Spicetify** siap pakai untuk **Windows & Linux** — tampilan bergaya Apple Music dengan efek *liquid/frosted glass*, lirik karaoke sinkronisasi per kata, dan ekstensi pilihan, bisa dipasang dengan **1 perintah**.

---

## Install Cepat (Windows)

> **Catatan:** Pastikan kamu belum menginstal Spotify dari **Microsoft Store** (jika ada, uninstall dulu; script ini otomatis menginstal Spotify versi desktop resmi dari web).

Buka **PowerShell** (sebagai user biasa, **tidak** perlu *Run as Administrator*), lalu jalankan:

```powershell
irm https://raw.githubusercontent.com/Ruphasa/custify/main/install.ps1 | iex
```

Script ini otomatis akan:
1. Menginstal **Spotify Desktop resmi** (jika belum terpasang).
2. Menginstal **Spicetify CLI** dan **Spicetify Marketplace**.
3. Memasang tema **LiquidMusic** (`color_scheme = auto`, mengikuti mode Terang/Gelap Windows).
4. Mengaktifkan seluruh ekstensi dan custom app di bawah ini, lalu langsung menjalankan `spicetify backup apply`.

---

## Install Cepat (Linux)

> **Butuh:** user biasa (**bukan root**), `sudo`, `curl`, `unzip`, dan sesi desktop (X11/Wayland). Spotify **Flatpak/Snap tidak didukung** Spicetify — uninstall dulu kalau ada.

**Arch / Manjaro** (Spotify diambil dari AUR, otomatis lewat `yay`/`paru`):

```bash
bash <(curl -s https://raw.githubusercontent.com/Ruphasa/custify/main/install.sh)
```

**Debian / Ubuntu** (repo resmi Spotify ditambahkan otomatis):

```bash
bash <(curl -s https://raw.githubusercontent.com/Ruphasa/custify/main/install.sh)
```

**Distro lain** (Fedora, openSUSE, dll.): install **Spotify Desktop resmi** dulu, lalu:

```bash
bash <(curl -s https://raw.githubusercontent.com/Ruphasa/custify/main/install.sh) --skip-spotify
```

Opsi tambahan:

| Opsi | Fungsi |
| --- | --- |
| `--skip-spotify` | Jangan install Spotify, pakai yang sudah terpasang |
| `--no-launch` | Jangan buka Spotify setelah selesai |
| `-h`, `--help` | Bantuan |

Script Linux melakukan hal yang sama seperti versi Windows: install **Spotify Desktop**, ambil alih kepemilikan folder Spotify (`sudo chown`) agar bisa di-patch, install **Spicetify CLI** + **Marketplace**, pasang tema **LiquidMusic** & semua ekstensi, lalu `spicetify backup apply`.

Setelah Spotify update lewat package manager, cukup jalankan ulang:

```bash
spicetify backup apply
```

Kalau update paket mengembalikan folder Spotify ke `root`:

```bash
sudo chown -R "$USER" /opt/spotify && spicetify backup apply
```

Mengembalikan ke Spotify standar:

```bash
bash <(curl -s https://raw.githubusercontent.com/Ruphasa/custify/main/uninstall.sh)
```

---

## Isi Setup Ini

### Tema
* **LiquidMusic** ([fraustiz/LiquidMusic](https://github.com/fraustiz/LiquidMusic)) — Desain bergaya Apple Music / iOS dengan *frosted & liquid glass*, *floating pill player*, warna aksen dinamis dari sampul album, serta tombol pengaturan langsung di dalam aplikasi.

### Ekstensi
* **Custify Shuffle+** (`custify-shuffle+.js`) — Algoritma acak murni Fisher-Yates tanpa bias, sekaligus **mengganti tombol Shuffle bawaan di playbar** agar langsung memakai Shuffle+ (plus menu klik kanan playlist/album/artis).
* **Spicy Lyrics** ([Spikerko/spicy-lyrics](https://github.com/Spikerko/spicy-lyrics)) — Lirik karaoke per kata, animasi halus, latar dinamis, romanisasi, dan fallback otomatis ke Apple Music / Spotify.
* **Sleep Timer Updated** ([Kamiloo13/spicetify-extensions](https://github.com/Kamiloo13/spicetify-extensions)) — Timer tidur (*auto-pause*) di pemutar desktop.
* **Song Stats** ([rxri/spicetify-extensions](https://github.com/rxri/spicetify-extensions)) — Menampilkan detail statistik & karakter audio lagu (klik kanan lagu → *View Song Stats*).
* **Ekstensi bawaan Spicetify:** `fullAppDisplay.js`, `keyboardShortcut.js`, `trashbin.js`.

### Custom Apps
* **Marketplace** — Browse dan pasang tema, ekstensi, atau CSS snippet tambahan langsung di dalam Spotify.
* **New Releases** — Pantau rilisan terbaru dari artis yang diikuti.

---

## Pengaturan yang Disarankan Setelah Login

1. **Sisakan 1 Tombol Lirik Saja (Spicy Lyrics):**
   * Klik **Foto Profil** (kanan atas) → **Spicy Lyrics Settings** → **Interface** → nyalakan **"Hide Spotify's Lyrics Button"**.
2. **Musik Nyambung Otomatis Seperti Autoplay YouTube Music:**
   * Buka **Settings** → **Autoplay** → nyalakan **"Autoplay similar songs when your music ends"** (pastikan ikon *Repeat* dalam kondisi mati agar autoplay aktif saat playlist selesai).
3. **Tetap Jalan di Background Saat Ditutup:**
   * Buka **Settings** → **Startup and window behavior** → aktifkan **"Close button should minimize Spotify to the tray"** / **"Minimize to system tray"**.
4. **Kustomisasi Tampilan LiquidMusic:**
   * Klik tombol **LiquidMusic** di bar atas (atau **Foto Profil → LiquidMusic**) untuk mengatur gaya kaca (*Frosted / Liquid / Clear*), latar (*Blur / Fluid / Animated*), posisi kontrol, dan tema *Dark / Light*.
   * *(Windows: pastikan **Transparency effects** di Settings → Personalization → Colors aktif. Linux: efek transparansi langsung jalan di X11/Wayland; kalau tampilan terasa berat, matikan *Blur/Fluid* di menu LiquidMusic.)*

---

## Jika Spotify Update Otomatis

Jika suatu saat aplikasi Spotify melakukan update dan tampilan kembali standar, cukup tutup Spotify lalu jalankan:

```powershell
spicetify backup apply
```

Di Linux, perintahnya sama (`spicetify backup apply`); kalau muncul error permission, jalankan `sudo chown -R "$USER" /opt/spotify` dulu.

---

## Mengembalikan ke Spotify Standar (Uninstall Patch)

Windows:

```powershell
irm https://raw.githubusercontent.com/Ruphasa/custify/main/uninstall.ps1 | iex
```

Linux:

```bash
bash <(curl -s https://raw.githubusercontent.com/Ruphasa/custify/main/uninstall.sh)
```

---

## Kredit
* [Spicetify](https://spicetify.app) & [Spicetify Marketplace](https://github.com/spicetify/marketplace)
* [LiquidMusic](https://github.com/fraustiz/LiquidMusic) oleh `fraustiz`
* [Spicy Lyrics](https://github.com/Spikerko/spicy-lyrics) oleh `Spikerko`
* [Sleep Timer Updated](https://github.com/Kamiloo13/spicetify-extensions) oleh `Kamiloo13`
* [Song Stats](https://github.com/rxri/spicetify-extensions) oleh `CharlieS1103` & `rxri`
