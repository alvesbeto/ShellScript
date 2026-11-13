#!/usr/bin/env bash

sudo /etc/init.d/apache2 stop 2>/dev/null || true
sudo systemctl stop apache2.service 2>/dev/null || true
sudo systemctl stop apache2 2>/dev/null || true
sudo systemctl disable apache2 2>/dev/null || true

sudo systemctl stop nginx.service 2>/dev/null || true
sudo systemctl stop nginx 2>/dev/null || true
sudo systemctl disable nginx 2>/dev/null || true

sudo apt remove -y nginx nginx-common apache2

echo " "
echo "Updates completed"
read -s -n 1 -p "Press Enter to exit..."
exit
