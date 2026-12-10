#!/usr/bin/env bash
# Custify - Spotify + Spicetify 1-Click Setup untuk Linux
# Pasangan dari install.ps1 (Windows): Spotify Desktop resmi + Spicetify,
# tema LiquidMusic, Spicy Lyrics, dan ekstensi pilihan.

set -euo pipefail

REPO_RAW_BASE="https://raw.githubusercontent.com/Ruphasa/custify/main"

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
SPICETIFY_DIR="$CONFIG_HOME/spicetify"
SPOTIFY_PREFS="$CONFIG_HOME/spotify/prefs"

THEME_NAME="LiquidMusic"
THEME_DIR="$SPICETIFY_DIR/Themes/$THEME_NAME"
EXT_DIR="$SPICETIFY_DIR/Extensions"

THEME_FILES=(
    "Themes/LiquidMusic/color.ini"
    "Themes/LiquidMusic/user.css"
    "Themes/LiquidMusic/theme.js"
)
EXT_FILES=(
    "Extensions/custify-shuffle+.js"
    "Extensions/spicy-lyrics.js"
    "Extensions/sleep-timer-updated.js"
    "Extensions/songstats.js"
)
EXTENSIONS=(
    "custify-shuffle+.js"
    "spicy-lyrics.js"
    "sleep-timer-updated.js"
    "songstats.js"
    "fullAppDisplay.js"
    "keyboardShortcut.js"
    "trashbin.js"
)

LAUNCH=1
SKIP_SPOTIFY=0
for arg in "$@"; do
    case "$arg" in
        --no-launch)     LAUNCH=0 ;;
        --skip-spotify)  SKIP_SPOTIFY=1 ;;
        -h|--help)
            cat <<'EOF'
Custify installer (Linux)

Pemakaian:
  bash install.sh [opsi]

Opsi:
  --skip-spotify   Jangan install Spotify (pakai yang sudah terpasang)
  --no-launch      Jangan buka Spotify setelah selesai
  -h, --help       Tampilkan bantuan ini
EOF
            exit 0
            ;;
        *) printf 'Opsi tidak dikenal: %s\n' "$arg" >&2; exit 1 ;;
    esac
done

SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
fi

if [ -t 1 ]; then
    C_RESET=$'\033[0m'; C_CYAN=$'\033[36m'; C_GREEN=$'\033[32m'
    C_YELLOW=$'\033[33m'; C_RED=$'\033[31m'; C_MAGENTA=$'\033[35m'
else
    C_RESET=""; C_CYAN=""; C_GREEN=""; C_YELLOW=""; C_RED=""; C_MAGENTA=""
fi

step() { printf '\n%s==> %s%s\n' "$C_CYAN" "$1" "$C_RESET"; }
ok()   { printf '  %s[OK]%s %s\n' "$C_GREEN" "$C_RESET" "$1"; }
warn() { printf '  %s[!]%s %s\n' "$C_YELLOW" "$C_RESET" "$1"; }
die()  { printf '  %s[!]%s %s\n' "$C_RED" "$C_RESET" "$1" >&2; exit 1; }

download_or_copy() {
    local rel="$1" dest="$2"
    mkdir -p "$(dirname -- "$dest")"
    if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/$rel" ]; then
        cp -f "$SCRIPT_DIR/$rel" "$dest"
        return 0
    fi
    curl -fsSL "$REPO_RAW_BASE/$rel" -o "$dest"
}

find_spotify_path() {
    local p
    for p in /opt/spotify /usr/share/spotify /usr/lib/spotify /opt/spotify/spotify-client; do
        if [ -x "$p/spotify" ]; then
            printf '%s\n' "$p"
            return 0
        fi
    done
    return 1
}

install_spotify() {
    if [ -d "$HOME/.var/app/com.spotify.Client" ]; then
        die "Terdeteksi Spotify Flatpak. Spicetify butuh Spotify desktop resmi (bukan Flatpak/Snap). Uninstall Flatpak-nya dulu, lalu jalankan ulang script ini."
    fi

    local distro=""
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        distro="${ID:-} ${ID_LIKE:-}"
    fi

    case "$distro" in
        *arch*)
            local helper=""
            for h in yay paru; do
                if command -v "$h" >/dev/null 2>&1; then helper="$h"; break; fi
            done
            [ -n "$helper" ] || die "Spotify ada di AUR dan tidak ada yay/paru. Install dulu: yay -S spotify (atau paru -S spotify), lalu jalankan ulang script ini."
            printf '  Menginstal Spotify (AUR) via %s...\n' "$helper"
            "$helper" -S --noconfirm --answerclean None --answerdiff None spotify
            ;;
        *debian*|*ubuntu*)
            command -v apt-get >/dev/null 2>&1 || die "apt-get tidak ditemukan."
            printf '  Menambahkan repo resmi Spotify...\n'
            sudo apt-get install -y curl gnupg >/dev/null
            curl -fsSL https://download.spotify.com/debian/pubkey_C85668DF69375001.gpg \
                | sudo gpg --dearmor --yes -o /etc/apt/trusted.gpg.d/spotify.gpg
            echo 'deb https://repository.spotify.com stable non-free' \
                | sudo tee /etc/apt/sources.list.d/spotify.list >/dev/null
            sudo apt-get update
            sudo apt-get install -y spotify-client
            ;;
        *fedora*|*rhel*|*suse*|*)
            die "Instal Spotify Desktop resmi secara manual dulu, lalu jalankan ulang: bash install.sh --skip-spotify"
            ;;
    esac
}

# ---------------------------------------------------------------------------

printf '%s===============================================%s\n' "$C_MAGENTA" "$C_RESET"
printf '%s  Custify - Spotify + Spicetify Setup (Linux) %s\n' "$C_MAGENTA" "$C_RESET"
printf '%s===============================================%s\n' "$C_MAGENTA" "$C_RESET"

if [ "$(id -u)" -eq 0 ]; then
    die "Jangan jalankan sebagai root. Jalankan sebagai user biasa (sudo dipakai otomatis bila perlu)."
fi

# 1. Spotify desktop
step "Memeriksa Spotify Desktop..."
SPOTIFY_PATH="$(find_spotify_path || true)"
if [ -z "$SPOTIFY_PATH" ]; then
    [ "$SKIP_SPOTIFY" -eq 0 ] || die "Spotify tidak ditemukan. Install dulu, atau jalankan tanpa --skip-spotify."
    step "Menginstal Spotify Desktop resmi..."
    install_spotify
    SPOTIFY_PATH="$(find_spotify_path || true)"
    [ -n "$SPOTIFY_PATH" ] || die "Spotify tidak ditemukan setelah instalasi."
fi
ok "Spotify ditemukan di $SPOTIFY_PATH"

# 2. Pastikan folder Spotify bisa ditulis (wajib untuk patch)
if [ ! -w "$SPOTIFY_PATH" ]; then
    warn "$SPOTIFY_PATH milik root, mengambil alih kepemilikan agar Spicetify bisa patch."
    command -v sudo >/dev/null 2>&1 || die "Butuh sudo untuk chown $SPOTIFY_PATH."
    sudo chown -R "$(id -u):$(id -g)" "$SPOTIFY_PATH"
fi

# 3. Prefs Spotify (dibuat Spotify saat pertama kali dibuka)
if [ ! -f "$SPOTIFY_PREFS" ]; then
    if [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
        die "File prefs belum ada. Buka Spotify sekali (sampai jendelanya muncul), tutup, lalu jalankan ulang script ini."
    fi
    step "Menginisialisasi file prefs Spotify..."
    "$SPOTIFY_PATH/spotify" >/dev/null 2>&1 &
    local_pid=$!
    for _ in $(seq 1 30); do
        [ -f "$SPOTIFY_PREFS" ] && break
        sleep 2
    done
    kill "$local_pid" 2>/dev/null || true
    pkill -x spotify 2>/dev/null || true
    sleep 1
    [ -f "$SPOTIFY_PREFS" ] || die "Prefs tidak terbentuk di $SPOTIFY_PREFS. Buka Spotify manual, login sebentar, lalu jalankan ulang."
fi
ok "File prefs siap."

# Tutup Spotify sebelum patch
if pgrep -x spotify >/dev/null 2>&1; then
    warn "Menutup Spotify yang sedang berjalan..."
    pkill -x spotify 2>/dev/null || true
    for _ in $(seq 1 10); do
        pgrep -x spotify >/dev/null 2>&1 || break
        sleep 1
    done
    pkill -9 -x spotify 2>/dev/null || true
fi

# 4. Spicetify CLI
step "Memeriksa Spicetify CLI..."
if ! command -v spicetify >/dev/null 2>&1; then
    printf '  Menginstal Spicetify CLI...\n'
    curl -fsSL https://raw.githubusercontent.com/spicetify/cli/main/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
    hash -r
fi
command -v spicetify >/dev/null 2>&1 || die "Spicetify CLI gagal terpasang."
ok "Spicetify CLI siap ($(spicetify -v 2>/dev/null | tail -1))"

if [ ! -f "$SPICETIFY_DIR/config-xpui.ini" ]; then
    spicetify path userdata >/dev/null 2>&1 || true
fi

# 5. Spicetify Marketplace
step "Memasang Spicetify Marketplace..."
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

rm -rf "$SPICETIFY_DIR/CustomApps/marketplace" "$SPICETIFY_DIR/Themes/marketplace"
mkdir -p "$SPICETIFY_DIR/CustomApps/marketplace" "$SPICETIFY_DIR/Themes/marketplace"

curl -fsSL -o "$tmp_dir/marketplace.zip" \
    https://github.com/spicetify/marketplace/releases/latest/download/marketplace.zip
unzip -q "$tmp_dir/marketplace.zip" -d "$SPICETIFY_DIR/CustomApps/marketplace"
if [ -d "$SPICETIFY_DIR/CustomApps/marketplace/marketplace-dist" ]; then
    mv "$SPICETIFY_DIR/CustomApps/marketplace/marketplace-dist"/* "$SPICETIFY_DIR/CustomApps/marketplace/"
    rmdir "$SPICETIFY_DIR/CustomApps/marketplace/marketplace-dist"
fi
curl -fsSL -o "$SPICETIFY_DIR/Themes/marketplace/color.ini" \
    https://raw.githubusercontent.com/spicetify/marketplace/main/resources/color.ini
ok "Marketplace siap."

# 6. Tema + ekstensi Custify
step "Memasang tema $THEME_NAME dan ekstensi..."
for f in "${THEME_FILES[@]}"; do
    download_or_copy "$f" "$SPICETIFY_DIR/$f"
done
mkdir -p "$EXT_DIR"
for f in "${EXT_FILES[@]}"; do
    download_or_copy "$f" "$SPICETIFY_DIR/$f"
done
ok "Tema dan ekstensi tersalin."

# 7. Konfigurasi Spicetify
step "Mengatur konfigurasi Spicetify..."
spicetify config spotify_path "$SPOTIFY_PATH" >/dev/null
spicetify config prefs_path "$SPOTIFY_PREFS" >/dev/null
spicetify config inject_css 1 replace_colors 1 overwrite_assets 1 inject_theme_js 1 >/dev/null
spicetify config current_theme "$THEME_NAME" color_scheme auto >/dev/null
spicetify config custom_apps marketplace >/dev/null
spicetify config custom_apps new-releases >/dev/null
for ext in "${EXTENSIONS[@]}"; do
    spicetify config extensions "$ext" >/dev/null
done
ok "Konfigurasi selesai."

# 8. Backup & apply
step "Menerapkan patch Spicetify ke Spotify..."
apply_log="$tmp_dir/apply.log"
if [ -d "$SPOTIFY_PATH/Apps/xpui" ]; then
    # Sudah pernah di-patch: cukup apply ulang.
    apply_cmd=(spicetify apply)
else
    apply_cmd=(spicetify backup apply)
fi

if ! "${apply_cmd[@]}" >"$apply_log" 2>&1; then
    warn "apply gagal, mencoba restore backup lalu apply ulang..."
    spicetify restore backup >/dev/null 2>&1 || true
    if ! spicetify backup apply >"$apply_log" 2>&1; then
        tr '\r' '\n' <"$apply_log" | tail -20 >&2
        die "Gagal menerapkan Spicetify. Pastikan Spotify tidak berjalan lalu coba lagi."
    fi
fi
ok "Spicetify berhasil diterapkan."

# 9. Jalankan Spotify
if [ "$LAUNCH" -eq 1 ]; then
    step "Meluncurkan Spotify..."
    nohup "$SPOTIFY_PATH/spotify" >/dev/null 2>&1 &
    disown 2>/dev/null || true
fi

printf '\n%s===============================================%s\n' "$C_GREEN" "$C_RESET"
printf '%s  Selesai! Custify sudah aktif di Spotify.     %s\n' "$C_GREEN" "$C_RESET"
printf '%s===============================================%s\n' "$C_GREEN" "$C_RESET"
cat <<'EOF'
Tips setelah login di Spotify:
  1. Agar tombol lirik cuma 1: Foto Profil -> Spicy Lyrics Settings -> Interface
     -> aktifkan 'Hide Spotify's Lyrics Button'.
  2. Agar musik nyambung otomatis: Settings -> Autoplay -> aktifkan
     'Autoplay similar songs when your music ends'.
  3. Atur gaya kaca/warna LiquidMusic: klik ikon LiquidMusic di bar atas
     atau menu profil -> LiquidMusic.

Catatan Linux:
  - Setelah Spotify update (mis. lewat package manager), jalankan ulang:
      spicetify backup apply
  - Kalau update paket mengembalikan kepemilikan /opt/spotify ke root:
      sudo chown -R "$USER" /opt/spotify && spicetify backup apply
  - Cara balik ke Spotify standar: bash uninstall.sh
EOF
