#!/usr/bin/env bash

# ## Adding/confirming 32-bit architecture ##
# sudo dpkg --add-architecture i386

# sudo apt update -y && sudo apt upgrade -y && sudo apt dist-upgrade -y && sudo apt autoclean && sudo apt autoremove -y

# sudo apt install curl -y
# sudo apt install software-properties-common -y
# sudo apt install apt-transport-https -y
# sudo apt-get install ca-certificates wget curl lsb-release -y
# sudo apt install lsb-release ca-certificates apt-transport-https software-properties-common gnupg2 -y
# sudo apt install build-essential -y
# sudo apt install dos2unix -y
# sudo apt install p7zip-rar p7zip-full lzma lzma-dev rar unrar-free p7zip ark ncompress -y
# sudo apt install network-manager-openvpn -y
# sudo apt install neovim -y
# sudo apt install clang -y
# sudo apt install cmake -y
# sudo apt install wget -y
# sudo apt install git git-flow -y
# sudo apt install zsh -y
# sudo apt install net-tools -y
# sudo apt install samba -y
# sudo apt install xrdp -y
# sudo apt install gcc -y
# sudo apt install g++ -y
# sudo apt install make -y
# sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev

# PHP 8.5 installation
sudo apt update -y
sudo apt install -y software-properties-common ca-certificates
sudo add-apt-repository ppa:ondrej/php -y
sudo apt update -y

mapfile -t old_packages < <(dpkg-query -W -f='${Package}\n' 'php8.0*' 'php8.1*' 2>/dev/null || true)
if ((${#old_packages[@]})); then
  sudo apt purge -y "${old_packages[@]}"
fi

PHP_PACKAGES=(
  openssl mcrypt php8.5 php8.5-mcrypt php8.5-common php8.5-mysql php8.5-sqlite3 php8.5-dom php8.5-bcmath
  php8.5-xml php8.5-xmlrpc php8.5-curl php8.5-gd php8.5-imagick php8.5-cli php8.5-dev php8.5-imap
  php8.5-mbstring php8.5-soap php8.5-zip php8.5-intl php8.5-cgi php8.5-pgsql php8.5-ldap
)
for package_name in "${PHP_PACKAGES[@]}"; do
  sudo apt install -y "$package_name"
done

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

# Open ports 80 and 443
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
# Open port 3306
sudo ufw allow 3306/tcp
# Open mail send/receive ports
sudo ufw allow 25/tcp
sudo ufw allow 465/tcp
sudo ufw allow 587/tcp
# Open port 22
sudo ufw allow 22/tcp
# Open port 5900 for VNC
sudo ufw allow 5900/tcp
# Open port 3389 for RDP
sudo ufw allow 3389/tcp
# Open FTP port
sudo ufw allow 21/tcp
# Allow http and https connections
sudo ufw allow http
sudo ufw allow https
sudo ufw allow 'Apache Full'
sudo ufw delete allow 'Apache'

# Set timezone to America/Sao_Paulo
sudo timedatectl set-timezone America/Sao_Paulo

sudo apt install -y apache2
sudo apt install -y libapache2-mod-php8.5
sudo apt install -y mariadb-server
sudo apt install -y mariadb-client
sudo apt install -y certbot
sudo apt install -y python3-certbot-apache
sudo a2enmod rewrite
sudo a2enmod headers
sudo a2enmod ssl
sudo systemctl enable apache2
sudo systemctl start apache2
sudo systemctl status apache2 --no-pager

sudo systemctl enable mariadb
sudo systemctl start mariadb
sudo systemctl status mariadb --no-pager

# Configure remote access to MariaDB
sudo sed -i 's/bind-address/#bind-address/g' /etc/mysql/mariadb.conf.d/50-server.cnf
sudo systemctl restart mariadb

echo "Enter the domain name for the SSL certificate"
read -r domain
if [[ -z "$domain" ]]; then
  echo "Empty domain. The script will exit."
  exit 1
fi

# blog.$domain subdomain configuration
sudo mkdir -p /var/www/blog
sudo tee "/etc/apache2/sites-available/blog.${domain}.conf" >/dev/null <<EOF
<VirtualHost *:80>
    ServerName blog.${domain}
    ServerAlias www.blog.${domain}
    DocumentRoot /var/www/blog
    <Directory /var/www/blog>
        Options Indexes FollowSymLinks MultiViews
        AllowOverride All
        Require all granted
    </Directory>
    ErrorLog \${APACHE_LOG_DIR}/blog.${domain}-error.log
    CustomLog \${APACHE_LOG_DIR}/blog.${domain}-access.log combined
</VirtualHost>
EOF

# app.$domain subdomain configuration
sudo mkdir -p /var/www/app
sudo tee "/etc/apache2/sites-available/app.${domain}.conf" >/dev/null <<EOF
<VirtualHost *:80>
    ServerName app.${domain}
    ServerAlias www.app.${domain}
    DocumentRoot /var/www/app/public
    <Directory /var/www/app/public>
        Options Indexes FollowSymLinks MultiViews
        AllowOverride All
        Require all granted
    </Directory>
    ErrorLog \${APACHE_LOG_DIR}/app.${domain}-error.log
    CustomLog \${APACHE_LOG_DIR}/app.${domain}-access.log combined
</VirtualHost>
EOF

# Primary domain configuration
sudo tee "/etc/apache2/sites-available/${domain}.conf" >/dev/null <<EOF
<VirtualHost *:80>
    ServerName ${domain}
    ServerAlias www.${domain}
    DocumentRoot /var/www/html
    <Directory /var/www/html>
        Options Indexes FollowSymLinks MultiViews
        AllowOverride All
        Require all granted
    </Directory>
    ErrorLog \${APACHE_LOG_DIR}/${domain}-error.log
    CustomLog \${APACHE_LOG_DIR}/${domain}-access.log combined
</VirtualHost>
EOF

sudo a2ensite "blog.${domain}.conf"
sudo a2ensite "app.${domain}.conf"
sudo a2ensite "${domain}.conf"
sudo systemctl reload apache2

sudo chown -R root:root /var/www/html /var/www/app /var/www/blog
sudo chmod -R 755 /var/www/html /var/www/app /var/www/blog

echo " "
echo "Server configured."
read -s -n 1 -p "Press Enter to exit..."
exit
