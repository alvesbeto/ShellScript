#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

# Not on Flathub; official .deb (Apidog Linux documentation)
URL_APIDOG_DEB_ZIP="https://file-assets.apidog.com/download/Apidog-linux-deb-latest.zip"

sudo apt install -y curl wget unzip ca-certificates

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$URL_APIDOG_DEB_ZIP" -o "$tmp_dir/apidog.zip"
else
  wget -q "$URL_APIDOG_DEB_ZIP" -O "$tmp_dir/apidog.zip"
fi

unzip -q "$tmp_dir/apidog.zip" -d "$tmp_dir"

shopt -s nullglob
for deb in "$tmp_dir"/apidog_*_amd64.deb "$tmp_dir"/*/apidog_*_amd64.deb; do
  sudo apt install -y "$deb"
done
shopt -u nullglob

echo " "
echo "Apidog installed."
read -s -n 1 -p "Press Enter to exit..."
exit
