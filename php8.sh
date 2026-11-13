#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

apt_refresh() {
  sudo apt update -y
  if [ -f /usr/bin/pkcon ]; then
    sudo pkcon update -y
  fi
}

sudo add-apt-repository ppa:ondrej/php -y
apt_refresh
sudo apt full-upgrade -y

PHP_PACKAGES=(
  openssl mcrypt php8.5 php8.5-mcrypt php8.5-common php8.5-mysql php8.5-sqlite3 php8.5-dom php8.5-bcmath
  php8.5-xml php8.5-xmlrpc php8.5-curl php8.5-gd php8.5-imagick php8.5-cli php8.5-dev php8.5-imap
  php8.5-mbstring php8.5-soap php8.5-zip php8.5-intl php8.5-cgi php8.5-pgsql php8.5-ldap php8.5-fpm
)
for package_name in "${PHP_PACKAGES[@]}"; do
  sudo apt install -y "$package_name"
done

sudo /etc/init.d/apache2 stop 2>/dev/null || true
sudo systemctl stop apache2.service 2>/dev/null || true
sudo systemctl stop apache2 2>/dev/null || true
sudo systemctl disable apache2 2>/dev/null || true
sudo apt remove apache2 -y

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

echo " "
echo "Updates completed"
read -s -n 1 -p "Press Enter to exit..."
exit
