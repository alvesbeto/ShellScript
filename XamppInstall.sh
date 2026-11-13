#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

USER_HOME=$HOME
WORK_DIR="$(mktemp -d)"
INSTALLER_URL="https://ufpr.dl.sourceforge.net/project/xampp/XAMPP%20Linux/5.6.40/xampp-linux-x64-5.6.40-1-installer.run"
INSTALLER_NAME="xampp-linux-x64-5.6.40-1-installer.run"
PHP_INI="/opt/lampp/etc/php.ini"

cleanup_work() {
  rm -rf "$WORK_DIR"
}

adjust_php_ini() {
  if [[ ! -f "$PHP_INI" ]]; then
    return
  fi
  sudo sed -i 's/display_errors=On/display_errors=Off/g' "$PHP_INI"
  sudo sed -i 's/short_open_tag=Off/short_open_tag=On/g' "$PHP_INI"
}

configure_xampp_shortcut() {
  local desktop_local="$USER_HOME/.local/share/applications/XAMPP.desktop"
  mkdir -p "$USER_HOME/.local/share/applications"
  rm -f "$desktop_local" "$USER_HOME/Desktop/XAMPP.desktop" \
    "$USER_HOME/Área de Trabalho/XAMPP.desktop"
  sudo rm -f /usr/share/applications/XAMPP.desktop

  cat >"$desktop_local" <<EOT
[Desktop Entry]
Encoding=UTF-8
Type=Application
Name=XAMPP Control Panel
Comment=Start and Stop XAMPP
Exec=sudo /opt/lampp/manager-linux-x64.run
Icon=/opt/lampp/htdocs/favicon.ico
Categories=Development
Terminal=true
EOT

  chown "$USER:$USER" "$desktop_local"
  chmod 755 "$desktop_local"
  ln -sf "$desktop_local" "$USER_HOME/Desktop/XAMPP.desktop"
  ln -sf "$desktop_local" "$USER_HOME/Área de Trabalho/XAMPP.desktop"
  sudo cp "$desktop_local" /usr/share/applications/XAMPP.desktop
  sudo chmod 755 /usr/share/applications/XAMPP.desktop
}

configure_user_links() {
  sudo ln -sf /opt/lampp/htdocs/ "$USER_HOME/htdocs"
  sudo chmod 777 -R "$USER_HOME/htdocs"
  sudo ln -sf /opt/lampp/bin/mysql /usr/bin/mysql
}

if [[ -d /opt/lampp/etc ]]; then
  echo "An XAMPP installation already exists at /opt/lampp."
  echo "To reinstall, remove /opt/lampp manually and run this script again."
  read -s -n 1 -p "Press any key to exit..."
  exit
fi

trap cleanup_work EXIT

(
  cd "$WORK_DIR" || exit 1
  wget -c "$INSTALLER_URL" -O "$INSTALLER_NAME"
  chmod 755 "$INSTALLER_NAME"
  sudo ./"$INSTALLER_NAME" --mode text --installer-language pt_BR
)

if [[ ! -d /opt/lampp/etc ]]; then
  echo "XAMPP installation did not complete."
  read -s -n 1 -p "Press any key to exit..."
  exit 1
fi

adjust_php_ini
configure_xampp_shortcut
configure_user_links

echo "XAMPP installed successfully."

read -s -n 1 -p "Press any key to exit..."
exit
