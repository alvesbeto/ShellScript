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

DOCKER_DOWNLOAD_URL="https://download.docker.com"
DOCKER_APT_CHANNEL="stable"
DOCKER_PACKAGES=(
  docker-ce
  docker-ce-cli
  containerd.io
  docker-compose-plugin
  docker-buildx-plugin
  docker-ce-rootless-extras
)

if [[ -r /etc/os-release ]]; then
  # shellcheck source=/dev/null
  . /etc/os-release
fi

DOCKER_USER="$(id -un 2>/dev/null || echo "$USER")"

resolve_debian_codename() {
  if [[ -n "${DEBIAN_CODENAME:-}" ]]; then
    return 0
  fi

  if [[ -n "${VERSION_CODENAME:-}" ]]; then
    DEBIAN_CODENAME="$VERSION_CODENAME"
    return 0
  fi

  if command -v lsb_release >/dev/null 2>&1; then
    DEBIAN_CODENAME="$(lsb_release -cs 2>/dev/null || true)"
    if [[ -n "$DEBIAN_CODENAME" ]]; then
      return 0
    fi
  fi

  if [[ -r /etc/debian_version ]]; then
    local debian_major
    debian_major="$(sed 's/\/.*//' /etc/debian_version | sed 's/\..*//')"
    case "$debian_major" in
      13 | 14 | forky) DEBIAN_CODENAME=trixie ;;
      12) DEBIAN_CODENAME=bookworm ;;
      11) DEBIAN_CODENAME=bullseye ;;
      10) DEBIAN_CODENAME=buster ;;
      9) DEBIAN_CODENAME=stretch ;;
      8) DEBIAN_CODENAME=jessie ;;
      *) DEBIAN_CODENAME=bookworm ;;
    esac
    return 0
  fi

  DEBIAN_CODENAME=bookworm
}

resolve_debian_codename

PPA_LIBRE="ppa:libreoffice/ppa"
PPA_INKS="ppa:inkscape.dev/stable"
PPA_PHP="ppa:ondrej/php"
PPA_GRAPHICS_DRIVERS="ppa:graphics-drivers/ppa"

URL_GOOGLE_CHROME="https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb"
URL_FDM="https://dn3.freedownloadmanager.org/6/latest/freedownloadmanager.deb"
URL_TERMIUS="https://autoupdate.termius.com/linux/Termius.deb"
URL_WORKB="https://dev.mysql.com/get/Downloads/MySQLGUITools/mysql-workbench-community_8.0.47-1ubuntu24.04_amd64.deb"

DOWNLOADS_DIR="$USER_HOME/Downloads/programs"

PRE_REPO_PACKAGES=(
  curl wget software-properties-common apt-transport-https ca-certificates gnupg git lsb-release
)

PACKAGES_TO_INSTALL=(
  build-essential apt-transport-https dos2unix
  language-pack-gnome-pt language-pack-kde-pt language-pack-pt-base mint-meta-codecs
  winff guvcview flameshot steam-installer steam-devices ratbagd gimp gimp-gmic gmic
  gimp-plugin-registry p7zip-rar p7zip-full lzma lzma-dev rar unrar-free p7zip ark ncompress
  qtbase5-dev vlc vlc-l10n gdebi-core gparted inkscape audacity libreoffice
  libreoffice-l10n-pt-br firefox-locale-pt ttf-mscorefonts-installer libdvd-pkg ffmpeg
  libavcodec-extra libdvdcss2 gpart libvulkan1 libvulkan1:i386 libgnutls30:i386 libldap2:i386
  libgpg-error0:i386 libxml2:i386 libasound2-plugins:i386 libsdl2-2.0-0:i386 libfreetype6:i386
  libdbus-1-3:i386 libsqlite3-0:i386 filezilla network-manager-openvpn vim clang cmake
  ninja-build pkg-config libgtk-3-dev zsh net-tools samba xrdp git git-flow openssl mcrypt
  php8.1 php8.1-mcrypt php8.1-common php8.1-mysql php8.1-sqlite3 php8.1-dom php8.1-bcmath
  php8.1-xml php8.1-xmlrpc php8.1-curl php8.1-gd php8.1-imagick php8.1-cli php8.1-dev
  php8.1-imap php8.1-mbstring php8.1-opcache php8.1-soap php8.1-zip php8.1-intl php8.1-cgi
  php8.1-pgsql php8.1-ldap gcc g++ make balena-etcher-electron code anydesk spotify-client
)

apt_refresh() {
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

configure_wine_repository() {
  local codename="$1"
  local url_sources
  url_sources="https://dl.winehq.org/wine-builds/debian/dists/${codename}/winehq-${codename}.sources"
  if ! curl -fsI "$url_sources" | grep -qE 'HTTP/[0-9.]+ 200'; then
    codename=bookworm
    url_sources="https://dl.winehq.org/wine-builds/debian/dists/bookworm/winehq-bookworm.sources"
  fi
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo wget -nv -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key
  sudo wget -NP /etc/apt/sources.list.d/ "$url_sources"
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

install_composer() {
  local tmp_composer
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
}

sudo dpkg --add-architecture i386
apt_refresh
maintain_system

for package_name in "${PRE_REPO_PACKAGES[@]}"; do
  sudo apt install "$package_name" -y
done

curl -1sLf 'https://dl.cloudsmith.io/public/balena/etcher/setup.deb.sh' | sudo -E bash

wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
sudo install -o root -g root -m 644 packages.microsoft.gpg /etc/apt/trusted.gpg.d/
sudo sh -c 'echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/trusted.gpg.d/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list'
rm -f packages.microsoft.gpg

sudo add-apt-repository "$PPA_INKS" -y
sudo add-apt-repository "$PPA_LIBRE" -y
sudo add-apt-repository "$PPA_PHP" -y
sudo add-apt-repository "$PPA_GRAPHICS_DRIVERS" -y

configure_wine_repository "$DEBIAN_CODENAME"

sudo mkdir -pm755 /etc/apt/keyrings
curl -fsSL https://packages.sury.org/php/apt.gpg | sudo gpg --dearmor -o /etc/apt/keyrings/sury-php.gpg
echo "deb [signed-by=/etc/apt/keyrings/sury-php.gpg] https://packages.sury.org/php/ ${DEBIAN_CODENAME} main" | sudo tee /etc/apt/sources.list.d/sury-php.list

sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://keys.anydesk.com/repos/DEB-GPG-KEY -o /etc/apt/keyrings/keys.anydesk.com.asc
sudo chmod a+r /etc/apt/keyrings/keys.anydesk.com.asc
echo "deb [signed-by=/etc/apt/keyrings/keys.anydesk.com.asc] https://deb.anydesk.com all main" | sudo tee /etc/apt/sources.list.d/anydesk-stable.list >/dev/null

curl -fsSL https://download.spotify.com/debian/pubkey_5384CE82BA52C83A.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/spotify.gpg
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/spotify.gpg] http://repository.spotify.com stable non-free" | sudo tee /etc/apt/sources.list.d/spotify.list

apt_refresh

mkdir -p "$DOWNLOADS_DIR"
wget -c "$URL_GOOGLE_CHROME" -P "$DOWNLOADS_DIR"
wget -c "$URL_FDM" -P "$DOWNLOADS_DIR"
wget -c "$URL_TERMIUS" -P "$DOWNLOADS_DIR"
wget -c "$URL_WORKB" -P "$DOWNLOADS_DIR"
install_downloaded_debs

for package_name in "${PACKAGES_TO_INSTALL[@]}"; do
  sudo apt install "$package_name" -y
done

sudo apt install -y libreoffice-styl*
sudo apt install -y steam:i386

sudo dpkg-reconfigure libdvd-pkg

sudo apt install -y --install-recommends winehq-stable

## Docker Engine (official APT)
sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL "$DOCKER_DOWNLOAD_URL/linux/debian/gpg" -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] $DOCKER_DOWNLOAD_URL/linux/debian $DEBIAN_CODENAME $DOCKER_APT_CHANNEL" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
apt_refresh
for package_name in "${DOCKER_PACKAGES[@]}"; do
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "$package_name"
done
if command -v systemctl >/dev/null 2>&1; then
  sudo systemctl enable --now docker.service 2>/dev/null || true
fi
getent group docker >/dev/null || sudo groupadd docker
if ! id -nG "$DOCKER_USER" | grep -qw docker; then
  sudo usermod -aG docker "$DOCKER_USER"
fi

sudo update-alternatives --set editor /usr/bin/code

sudo rm -rf "$USER_HOME/.wine"
WINEPREFIX="$USER_HOME/.wine" WINEARCH=win32 wine wineboot

sudo /etc/init.d/apache2 stop 2>/dev/null || true
sudo systemctl stop apache2.service 2>/dev/null || true
sudo systemctl stop apache2 2>/dev/null || true
sudo systemctl disable apache2 2>/dev/null || true
sudo apt remove apache2 -y

apt_refresh
maintain_system

bash "$(dirname "${BASH_SOURCE[0]}")/nvm.sh"

install_composer

flatpak install flathub com.getpostman.Postman -y
flatpak update -y

sudo rm -rf "$DOWNLOADS_DIR"

echo "Updates completed"
read -s -n 1 -p "Press Enter to exit..."
exit
