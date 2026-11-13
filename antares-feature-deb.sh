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

# Pre-built Antares .deb (feature/runCommandAtLine) on Google Drive:
# https://drive.google.com/file/d/1BB1HUKe87K2NEY4UKjQrbLV2zwFw-ALh/view?usp=drive_link
ANTARES_GDRIVE_FILE_ID="1BB1HUKe87K2NEY4UKjQrbLV2zwFw-ALh"

DOWNLOAD_DIR="$(mktemp -d)"
INSTALLER_DEB="${DOWNLOAD_DIR}/antares-linux_amd64.deb"

cleanup_download_dir() {
  rm -rf "$DOWNLOAD_DIR"
}

trap cleanup_download_dir EXIT

remove_installed_antares() {
  if dpkg -l antares 2>/dev/null | grep -q '^ii'; then
    sudo apt remove -y antares
  fi
  sudo apt autoremove -y
}

parse_gdrive_hidden_field() {
  local html_file="$1"
  local field_name="$2"
  sed -n "s/.*name=\"${field_name}\" value=\"\\([^\"]*\\)\".*/\\1/p" "$html_file" | head -1
}

download_antares_deb_from_gdrive() {
  local dest="$1"
  local warning_page cookies confirm_token file_uuid

  warning_page="$(mktemp)"
  cookies="$(mktemp)"

  if ! curl -fsSL -c "$cookies" \
    "https://drive.google.com/uc?export=download&id=${ANTARES_GDRIVE_FILE_ID}" \
    -o "$warning_page"; then
    echo "Failed to reach Google Drive."
    rm -f "$warning_page" "$cookies"
    return 1
  fi

  if file -b "$warning_page" | grep -qiE 'HTML|ASCII text'; then
    confirm_token="$(parse_gdrive_hidden_field "$warning_page" confirm)"
    file_uuid="$(parse_gdrive_hidden_field "$warning_page" uuid)"
    rm -f "$warning_page"

    if [[ -z "$confirm_token" || -z "$file_uuid" ]]; then
      echo "Could not parse Google Drive download confirmation page."
      rm -f "$cookies"
      return 1
    fi

    if ! curl -fsSL -b "$cookies" -c "$cookies" -L \
      -o "$dest" \
      "https://drive.usercontent.google.com/download?id=${ANTARES_GDRIVE_FILE_ID}&export=download&confirm=${confirm_token}&uuid=${file_uuid}"; then
      echo "Failed to download Antares .deb from Google Drive."
      rm -f "$cookies"
      return 1
    fi
  else
    mv "$warning_page" "$dest"
  fi

  rm -f "$cookies"

  if ! file -b "$dest" | grep -qi 'debian binary package'; then
    echo "Downloaded file is not a Debian package (check Drive link or permissions)."
    return 1
  fi
}

sudo apt install -y curl ca-certificates

remove_installed_antares

echo "Downloading pre-built Antares .deb from Google Drive..."
if ! download_antares_deb_from_gdrive "$INSTALLER_DEB"; then
  read -s -n 1 -p "Press Enter to exit..."
  exit 1
fi

echo "Installing ${INSTALLER_DEB}"
sudo apt install -y "$INSTALLER_DEB"

echo " "
echo "Antares installed (pre-built package from Google Drive)."
echo "Package version: $(dpkg -s antares 2>/dev/null | awk -F': ' '/^Version:/{print $2}')"
read -s -n 1 -p "Press Enter to exit..."
exit
