#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

sudo apt update -y
if [ -f /usr/bin/pkcon ]; then
  sudo pkcon update -y
fi

for package_name in ca-certificates curl gnupg wget apt-transport-https; do
  sudo apt install -y "$package_name"
done

if [ -f /usr/bin/windsurf ]; then
  sudo update-alternatives --remove-all editor 2>/dev/null || true
  sudo update-alternatives --remove-all windsurf 2>/dev/null || true
fi

sudo apt remove -y windsurf 2>/dev/null || true
sudo rm -f windsurf-stable.gpg
sudo rm -f /etc/apt/sources.list.d/windsurf.list

sudo install -m 0755 -d /etc/apt/keyrings
wget -qO- "https://windsurf-stable.codeiumdata.com/wVxQEIWkwPUEAGf3/windsurf.gpg" | gpg --dearmor | sudo tee /etc/apt/keyrings/windsurf-stable.gpg >/dev/null
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/windsurf-stable.gpg] https://windsurf-stable.codeiumdata.com/wVxQEIWkwPUEAGf3/apt stable main" | sudo tee /etc/apt/sources.list.d/windsurf.list >/dev/null

sudo apt update -y
sudo apt install -y windsurf

echo " "
echo "Windsurf installed successfully!"
echo " "
echo "To run Windsurf, search the applications menu or run:"
echo " "
echo "    windsurf"
echo " "
echo "Press any key to exit..."
read -s -n 1 -p " "

clear
exit
