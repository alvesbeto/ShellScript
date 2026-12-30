#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

if [[ -r /etc/os-release ]]; then
  # shellcheck source=/dev/null
  . /etc/os-release
fi

if [[ -z "${WINE_CODENAME:-}" ]]; then
  if [[ -n "${UBUNTU_CODENAME:-}" ]]; then
    WINE_CODENAME="$UBUNTU_CODENAME"
  elif [[ "${ID:-}" == ubuntu ]]; then
    WINE_CODENAME="${VERSION_CODENAME:-$(lsb_release -cs 2>/dev/null || echo noble)}"
  else
    WINE_CODENAME="$(lsb_release -cs 2>/dev/null || echo noble)"
  fi
fi

sudo dpkg --add-architecture i386

sudo add-apt-repository ppa:lutris-team/lutris -y
sudo apt update -y
sudo apt install -y lutris

url_sources="https://dl.winehq.org/wine-builds/ubuntu/dists/${WINE_CODENAME}/winehq-${WINE_CODENAME}.sources"
if ! wget --spider -q "$url_sources" 2>/dev/null; then
  WINE_CODENAME=noble
  url_sources="https://dl.winehq.org/wine-builds/ubuntu/dists/noble/winehq-noble.sources"
fi

sudo mkdir -pm755 /etc/apt/keyrings
sudo wget -nv -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key
sudo wget -NP /etc/apt/sources.list.d/ "$url_sources"

sudo apt update -y
sudo apt install -y --install-recommends winehq-stable

sudo rm -rf "$HOME/.wine"
WINEPREFIX="$HOME/.wine" WINEARCH=win32 wine wineboot

winetricks cmd corefonts msxml6 riched20 gdiplus dotnet452

read -s -n 1 -p "Press any key to exit..."
exit