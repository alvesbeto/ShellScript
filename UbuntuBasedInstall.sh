#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

# ----------------------------- VARIABLES ----------------------------- #

USER_HOME=$HOME
if [[ -r /etc/os-release ]]; then
  # shellcheck source=/dev/null
  . /etc/os-release
fi
resolve_ubuntu_codename() {
  if [[ -n "${UBUNTU_CODENAME:-}" ]]; then
    return 0
  fi

  if [[ -n "${DISTRO:-}" ]]; then
    UBUNTU_CODENAME="$DISTRO"
    return 0
  fi

  if [[ -n "${VERSION_CODENAME:-}" ]]; then
    UBUNTU_CODENAME="$VERSION_CODENAME"
    return 0
  fi

  if command -v lsb_release >/dev/null 2>&1; then
    UBUNTU_CODENAME="$(lsb_release -cs 2>/dev/null || true)"
    if [[ -n "$UBUNTU_CODENAME" ]]; then
      return 0
    fi
  fi

  if [[ -r /etc/lsb-release ]]; then
    # shellcheck source=/dev/null
    . /etc/lsb-release
    if [[ -n "${DISTRIB_CODENAME:-}" ]]; then
      UBUNTU_CODENAME="$DISTRIB_CODENAME"
      return 0
    fi
  fi

  if [[ "${ID:-}" == ubuntu ]]; then
    UBUNTU_CODENAME=noble
    return 0
  fi

  UBUNTU_CODENAME="$(lsb_release -cs 2>/dev/null || echo noble)"
}

resolve_ubuntu_codename

PPA_INKS="ppa:inkscape.dev/stable"
PPA_PHP="ppa:ondrej/php"
PPA_GRAPHICS_DRIVERS="ppa:graphics-drivers/ppa"

# .deb with stable URL (redirects to current build)
URL_GOOGLE_CHROME="https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb"
URL_FDM="https://dn3.freedownloadmanager.org/6/latest/freedownloadmanager.deb"

# MySQL Workbench: fixed version 8.0.47 (.deb varies by Ubuntu codename)
case "$UBUNTU_CODENAME" in
  jammy) WORKBENCH_SUFFIX=ubuntu22.04 ;;
  noble) WORKBENCH_SUFFIX=ubuntu24.04 ;;
  oracular | questing) WORKBENCH_SUFFIX=ubuntu24.10 ;;
  *) WORKBENCH_SUFFIX=ubuntu24.04 ;;
esac
URL_WORKB="https://dev.mysql.com/get/Downloads/MySQLGUITools/mysql-workbench-community_8.0.47-1${WORKBENCH_SUFFIX}_amd64.deb"

DOWNLOADS_DIR="$USER_HOME/Downloads/programs"
CDN_BASE="https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master"

PRE_REPO_PACKAGES=(
  curl wget software-properties-common apt-transport-https ca-certificates gnupg git xclip
)

# Operator-requested catalog (Flatpak Flathub; Antigravity via FlatPark)
FLATHUB_APPS=(
  com.getpostman.Postman
  com.visualstudio.code
  com.termius.Termius
  org.filezillaproject.Filezilla
  com.valvesoftware.Steam
  com.spotify.Client
  com.discordapp.Discord
  com.atlauncher.ATLauncher
  ai.lmstudio.lm-studio
  com.obsproject.Studio
  org.telegram.desktop
  ai.opencode.opencode
  com.usebruno.Bruno
)

FLATPARK_APPS=(
  com.google.Antigravity
  com.google.AntigravityIDE
)

PACKAGES_TO_INSTALL=(
  numlockx apt-transport-https build-essential dos2unix
  language-pack-gnome-pt language-pack-kde-pt language-pack-pt-base
  winff guvcview flameshot ratbagd gimp gimp-gmic gmic gimp-plugin-registry
  p7zip-rar p7zip-full lzma lzma-dev rar unrar-free p7zip ark ncompress qtbase5-dev
  vlc vlc-l10n gdebi-core gparted inkscape audacity
  firefox-locale-pt ttf-mscorefonts-installer ubuntu-restricted-extras libdvd-pkg ffmpeg
  libavcodec-extra libdvdcss2 gpart libvulkan1 libvulkan1:i386 libgnutls30:i386 libldap2:i386
  libgpg-error0:i386 libxml2:i386 libasound2-plugins:i386 libsdl2-2.0-0:i386 libfreetype6:i386
  libdbus-1-3:i386 libsqlite3-0:i386 network-manager-openvpn vim clang cmake
  ninja-build pkg-config libgtk-3-dev liblzma-dev wget gcc g++ make balena-etcher-electron
  anydesk zsh net-tools samba xrdp git git-flow openssl mcrypt
)

call_tool() {
  local name="$1"
  local path
  path="$(dirname "${BASH_SOURCE[0]}")/$name"
  if [[ -f "$path" ]]; then
    bash "$path"
    return
  fi
  bash -c "$(curl -fsSL "$CDN_BASE/$name")"
}

sanitize_cursor_repository() {
  local list_file="/etc/apt/sources.list.d/cursor.list"
  local keyring="/etc/apt/keyrings/cursor.gpg"

  if [[ ! -f "$list_file" ]]; then
    return 0
  fi

  if ! curl -fsI "https://downloads.cursor.com/aptrepo/dists/stable/InRelease" 2>/dev/null | grep -qE 'HTTP/[0-9.]+ 200'; then
    sudo rm -f "$list_file" "$keyring"
    sudo rm -f /etc/apt/trusted.gpg.d/cursor.gpg /etc/apt/trusted.gpg.d/anysphere.gpg 2>/dev/null || true
    echo "Cursor APT repository removed (InRelease unreachable)."
    return 0
  fi

  if grep -q 'signed-by=.*cursor\.gpg' "$list_file" 2>/dev/null && [[ -f "$keyring" ]]; then
    return 0
  fi

  sudo install -m 0755 -d /etc/apt/keyrings
  if ! curl -fsSL https://downloads.cursor.com/keys/anysphere.asc | gpg --dearmor | sudo tee "$keyring" >/dev/null; then
    sudo rm -f "$list_file" "$keyring"
    echo "Cursor APT repository removed (GPG key unavailable)."
    return 0
  fi

  echo "deb [arch=amd64,arm64 signed-by=$keyring] https://downloads.cursor.com/aptrepo stable main" | sudo tee "$list_file" >/dev/null
}

clean_discontinued_sources() {
  sudo rm -f /etc/apt/sources.list.d/yarn.list /etc/apt/sources.list.d/nodesource.list
  sudo rm -f /usr/share/keyrings/yarnkey.gpg
  if compgen -G "/etc/apt/sources.list.d/*gimp*" >/dev/null \
    || grep -rq 'ubuntuhandbook1/gimp' /etc/apt/sources.list.d/ 2>/dev/null; then
    sudo add-apt-repository -y --remove ppa:ubuntuhandbook1/gimp 2>/dev/null || true
  fi
}

apt_refresh() {
  sanitize_cursor_repository
  clean_discontinued_sources
  sudo apt update -y
  if [ -f /usr/bin/pkcon ]; then
    sudo pkcon update -y
  fi
}

maintain_system() {
  sudo apt full-upgrade -y
  sudo apt autoremove -y
  sudo apt autoclean
}

# WineHQ: official .sources (avoids deprecated apt-key)
configure_wine_repository() {
  local codename="$1"
  local url_sources
  url_sources="https://dl.winehq.org/wine-builds/ubuntu/dists/${codename}/winehq-${codename}.sources"
  if ! curl -fsI "$url_sources" | grep -qE 'HTTP/[0-9.]+ 200'; then
    codename=noble
    url_sources="https://dl.winehq.org/wine-builds/ubuntu/dists/noble/winehq-noble.sources"
  fi
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo wget -nv -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key
  sudo wget -NP /etc/apt/sources.list.d/ "$url_sources"
}

install_winehq_stack() {
  apt_refresh
  sudo apt-mark unhold wine-stable winehq-stable wine-stable-amd64 wine-stable-i386 2>/dev/null || true

  local winehq_packages=(
    wine-stable-amd64
    wine-stable-i386
    wine-stable
    winehq-stable
  )
  for package_name in "${winehq_packages[@]}"; do
    sudo apt install -y --install-recommends "$package_name" || true
  done

  if ! command -v wine >/dev/null 2>&1; then
    echo "WineHQ install incomplete; trying distribution wine packages."
    for package_name in wine wine64 wine32; do
      sudo apt install -y "$package_name" || true
    done
  fi
}

install_downloaded_debs() {
  local deb
  shopt -s nullglob
  for deb in "$DOWNLOADS_DIR"/*.deb; do
    sudo apt install -y "$deb"
  done
  shopt -u nullglob
  sudo apt --fix-broken install -y
}

configure_flatpak_remotes() {
  for package_name in flatpak; do
    sudo apt install "$package_name" -y
  done
  flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  flatpak remote-add --if-not-exists flatpark https://dl.flatpark.org/flatpark.flatpakrepo
}

install_flatpak_catalog() {
  local remote="$1"
  shift
  local app_id
  for app_id in "$@"; do
    flatpak install -y "$remote" "$app_id"
  done
}

## Base preparation ##
sudo dpkg --add-architecture i386
apt_refresh

if [ -f /etc/linuxmint/info ]; then
  sudo mintsources
  apt_refresh
fi

maintain_system

for package_name in "${PRE_REPO_PACKAGES[@]}"; do
  sudo apt install "$package_name" -y
done

## Third-party repositories (one update round after all) ##
curl -1sLf 'https://dl.cloudsmith.io/public/balena/etcher/setup.deb.sh' | sudo -E bash

sudo add-apt-repository "$PPA_INKS" -y
sudo add-apt-repository "$PPA_PHP" -y
sudo add-apt-repository "$PPA_GRAPHICS_DRIVERS" -y

configure_wine_repository "$UBUNTU_CODENAME"

sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://keys.anydesk.com/repos/DEB-GPG-KEY -o /etc/apt/keyrings/keys.anydesk.com.asc
sudo chmod a+r /etc/apt/keyrings/keys.anydesk.com.asc
echo "deb [signed-by=/etc/apt/keyrings/keys.anydesk.com.asc] https://deb.anydesk.com all main" | sudo tee /etc/apt/sources.list.d/anydesk-stable.list >/dev/null

apt_refresh

## .deb packages outside repositories (one at a time: isolated failure, deps via apt) ##
mkdir -p "$DOWNLOADS_DIR"
wget -c "$URL_GOOGLE_CHROME" -P "$DOWNLOADS_DIR"
wget -c "$URL_FDM" -P "$DOWNLOADS_DIR"
wget -c "$URL_WORKB" -P "$DOWNLOADS_DIR"
install_downloaded_debs

# Installs are separate so one package failure does not block the rest
for package_name in "${PACKAGES_TO_INSTALL[@]}"; do
  sudo apt install "$package_name" -y
done

if [ -f /etc/linuxmint/info ]; then
  sudo apt install -y --install-recommends mint-meta-codecs
fi

install_winehq_stack

sudo dpkg-reconfigure libdvd-pkg

call_tool php8.sh
call_tool docker.sh

if command -v wine >/dev/null 2>&1; then
  sudo rm -rf "$USER_HOME/.wine"
  WINEPREFIX="$USER_HOME/.wine" WINEARCH=win32 wine wineboot
else
  echo "Wine not available; skipping wineboot."
fi

call_tool removeApacheNginx.sh

apt_refresh
maintain_system

tmp_composer="$(mktemp -d)"
(
  cd "$tmp_composer" || exit 1
  php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
  php composer-setup.php
  php -r "unlink('composer-setup.php');"
  sudo mv composer.phar /usr/local/bin/composer
)
rm -rf "$tmp_composer"
composer self-update

configure_flatpak_remotes
install_flatpak_catalog flathub "${FLATHUB_APPS[@]}"
install_flatpak_catalog flatpark "${FLATPARK_APPS[@]}"

call_tool apidog.sh
call_tool claude-code.sh
call_tool cursor.sh
call_tool nvm.sh
call_tool antares-feature-deb.sh
call_tool zsh.sh

if [ -f /etc/linuxmint/info ]; then
  sudo rm -f /etc/apt/preferences.d/nosnap.pref
  for package_name in snapd; do
    sudo apt install "$package_name" -y
  done
  sudo snap install flutter --classic
fi

if command -v flutter >/dev/null 2>&1; then
  flutter sdk-path
  flutter config --no-analytics
  flutter upgrade
fi

flatpak install -y flathub io.podman_desktop.PodmanDesktop

flatpak update -y
if command -v snap >/dev/null 2>&1; then
  sudo snap refresh
fi

sudo rm -rf "$DOWNLOADS_DIR"

echo "Updates completed"
read -s -n 1 -p "Press Enter to exit..."
exit
