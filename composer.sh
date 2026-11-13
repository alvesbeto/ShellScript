#!/usr/bin/env bash

echo " "
echo "Installing Composer..."
echo " "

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
