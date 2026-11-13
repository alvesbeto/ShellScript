#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

# Claude Code: official APT repository (stable channel)
for package_name in curl gnupg ca-certificates apt-transport-https; do
  sudo apt install "$package_name" -y
done

sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://downloads.claude.ai/keys/claude-code.asc -o /etc/apt/keyrings/claude-code.asc
echo "deb [signed-by=/etc/apt/keyrings/claude-code.asc] https://downloads.claude.ai/claude-code/apt/stable stable main" | sudo tee /etc/apt/sources.list.d/claude-code.list >/dev/null

sudo apt update -y
sudo apt install -y claude-code

echo " "
echo "Claude Code installed (claude-code)."
read -s -n 1 -p "Press Enter to exit..."
exit
