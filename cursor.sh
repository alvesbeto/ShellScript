#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

if [ ! -f /etc/debian_version ]; then
  echo "Non-Debian distribution detected"
  exit 1
fi

echo "Debian-based distribution detected"

# .deb postinst may register aptrepo without a key; fix or remove so apt update does not break.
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

for package_name in libfuse2 fuse3 curl wget ca-certificates gnupg; do
  sudo apt install -y "$package_name"
done

sanitize_cursor_repository

sudo apt update -y
if [ -f /usr/bin/pkcon ]; then
  sudo pkcon update -y
fi

CURSOR_API_URL="https://cursor.com/api/download?platform=linux-x64&releaseTrack=stable"
CURSOR_DOWNLOAD_INFO="$(curl -fsSL "$CURSOR_API_URL")"
CURSOR_DEB_URL="$(echo "$CURSOR_DOWNLOAD_INFO" | grep -o '"debUrl":"[^"]*' | cut -d'"' -f4)"
CURSOR_VERSION="$(echo "$CURSOR_DOWNLOAD_INFO" | grep -o '"version":"[^"]*' | cut -d'"' -f4)"

if [ -z "$CURSOR_DEB_URL" ] || [ -z "$CURSOR_VERSION" ]; then
  echo "Error obtaining Cursor download information"
  exit 1
fi

echo "Cursor $CURSOR_VERSION (stable) — updating via .deb"

deb_path="$(mktemp --suffix=.cursor.deb)"
trap 'rm -f "$deb_path"' EXIT

if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$CURSOR_DEB_URL" -o "$deb_path"
else
  wget -q -O "$deb_path" "$CURSOR_DEB_URL"
fi

sudo apt install -y "$deb_path"

sanitize_cursor_repository

sudo apt update -y 2>/dev/null || true

echo "Cursor updated to $CURSOR_VERSION."
echo "Launch from the applications menu or run: cursor"
