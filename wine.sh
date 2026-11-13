#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

sudo dpkg --add-architecture i386

sudo add-apt-repository ppa:lutris-team/lutris -y
sudo apt update -y
sudo apt install -y lutris

WINE_CODENAME=focal
url_sources="https://dl.winehq.org/wine-builds/ubuntu/dists/${WINE_CODENAME}/winehq-${WINE_CODENAME}.sources"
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
