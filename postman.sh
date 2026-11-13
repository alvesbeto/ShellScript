#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

# Official tarball (no Snap). Reference: gist prrao87 install_postman_mint_no_snap
URL_POSTMAN_LINUX64="https://dl.pstmn.io/download/latest/linux64"
URL_POSTMAN_LINUX_64="https://dl.pstmn.io/download/latest/linux_64"
INSTALL_DIR="/opt/Postman"

download_postman() {
  local dest="$1"
  local url
  for url in "$URL_POSTMAN_LINUX64" "$URL_POSTMAN_LINUX_64"; do
    if command -v curl >/dev/null 2>&1; then
      if curl -fsSL "$url" -o "$dest"; then
        return 0
      fi
    elif wget -q -O "$dest" "$url"; then
      return 0
    fi
  done
  echo "Failed to download Postman."
  exit 1
}

locate_postman_binary() {
  if [[ -x "$INSTALL_DIR/Postman" ]]; then
    echo "$INSTALL_DIR/Postman"
    return
  fi
  if [[ -x "$INSTALL_DIR/app/Postman" ]]; then
    echo "$INSTALL_DIR/app/Postman"
    return
  fi
  find "$INSTALL_DIR" -maxdepth 4 -type f -name Postman -perm -u+x 2>/dev/null | head -1
}

locate_postman_icon() {
  local candidate="$INSTALL_DIR/app/resources/app/assets/icon.png"
  if [[ -f "$candidate" ]]; then
    echo "$candidate"
    return
  fi
  find "$INSTALL_DIR" -type f -name 'icon.png' 2>/dev/null | head -1
}

tmp_archive="$(mktemp --suffix=.postman.tar.gz)"
download_postman "$tmp_archive"

sudo rm -rf "$INSTALL_DIR"
sudo rm -f /usr/bin/postman
sudo rm -f /usr/share/applications/postman.desktop /usr/share/applications/Postman.desktop

sudo tar -xzf "$tmp_archive" -C /opt
rm -f "$tmp_archive"

POSTMAN_BIN="$(locate_postman_binary)"
if [[ -z "$POSTMAN_BIN" ]]; then
  echo "Postman binary not found after extraction in $INSTALL_DIR"
  exit 1
fi

sudo chmod -R a+rX "$INSTALL_DIR"
sudo ln -sf "$POSTMAN_BIN" /usr/bin/postman

ICON_PATH="$(locate_postman_icon)"
if [[ -z "$ICON_PATH" ]]; then
  ICON_PATH=application-x-executable
fi

sudo tee /usr/share/applications/postman.desktop >/dev/null <<EOF
[Desktop Entry]
Type=Application
Name=Postman
Comment=Postman Desktop App
GenericName=API Client
Exec="$POSTMAN_BIN" %U
Icon=$ICON_PATH
Terminal=false
Categories=Development;Code;
StartupWMClass=Postman
Keywords=postman;api;rest;http;client;
EOF

sudo chmod 644 /usr/share/applications/postman.desktop
if command -v update-desktop-database >/dev/null 2>&1; then
  sudo update-desktop-database /usr/share/applications/ 2>/dev/null || true
fi

echo " "
echo "Postman installed successfully!"
echo " "
echo "To run Postman, search the applications menu or run:"
echo " "
echo "    postman"
echo " "
echo "To uninstall Postman, run:"
echo " "
echo "    sudo rm -rf $INSTALL_DIR /usr/share/applications/postman.desktop /usr/bin/postman && sudo update-desktop-database /usr/share/applications/ 2>/dev/null || true"
echo " "
echo "Press any key to exit..."
read -s -n 1 -p " "

clear
exit
