#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

read -p "Enter your authentication token:" KEY_TOKEN

for package_name in ca-certificates curl gnupg; do
  sudo apt install -y "$package_name"
done
sudo mkdir -pm755 /etc/apt/keyrings
curl -fsSL https://ngrok-agent.s3.amazonaws.com/ngrok.asc | sudo gpg --dearmor -o /etc/apt/keyrings/ngrok.gpg
echo "deb [signed-by=/etc/apt/keyrings/ngrok.gpg] https://ngrok-agent.s3.amazonaws.com bookworm main" | sudo tee /etc/apt/sources.list.d/ngrok.list
sudo apt update -y
sudo apt install -y ngrok

ngrok config add-authtoken "$KEY_TOKEN"

echo " "
echo "Updates completed"
read -s -n 1 -p "Press Enter to exit..."
exit
