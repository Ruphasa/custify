# Custify

Setup **Spotify Desktop + Spicetify** siap pakai untuk Windows — tampilan bergaya Apple Music dengan efek *liquid/frosted glass*, lirik karaoke sinkronisasi per kata, dan ekstensi pilihan, bisa dipasang dengan **1 perintah PowerShell**.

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
   * *(Pastikan **Transparency effects** di Windows Settings → Personalization → Colors aktif agar efek kaca tampil maksimal).*

---

## Jika Spotify Update Otomatis

Jika suatu saat aplikasi Spotify melakukan update dan tampilan kembali standar, cukup tutup Spotify lalu jalankan:

```powershell
spicetify backup apply
```

---

## Mengembalikan ke Spotify Standar (Uninstall Patch)

```powershell
irm https://raw.githubusercontent.com/Ruphasa/custify/main/uninstall.ps1 | iex
```

---

## Kredit
* [Spicetify](https://spicetify.app) & [Spicetify Marketplace](https://github.com/spicetify/marketplace)
* [LiquidMusic](https://github.com/fraustiz/LiquidMusic) oleh `fraustiz`
* [Spicy Lyrics](https://github.com/Spikerko/spicy-lyrics) oleh `Spikerko`
* [Sleep Timer Updated](https://github.com/Kamiloo13/spicetify-extensions) oleh `Kamiloo13`
* [Song Stats](https://github.com/rxri/spicetify-extensions) oleh `CharlieS1103` & `rxri`
