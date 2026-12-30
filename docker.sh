#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi

# ----------------------------- VARIABLES ----------------------------- #

if [[ -r /etc/os-release ]]; then
  # shellcheck source=/dev/null
  . /etc/os-release
fi

if [[ -z "${DISTRO:-}" ]]; then
  if [[ -n "${UBUNTU_CODENAME:-}" ]]; then
    DISTRO="$UBUNTU_CODENAME"
  elif [[ "${ID:-}" == ubuntu ]]; then
    DISTRO="${VERSION_CODENAME:-$(lsb_release -cs 2>/dev/null || echo noble)}"
  else
    DISTRO="$(lsb_release -cs 2>/dev/null || echo noble)"
  fi
fi

sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
sudo apt-get update -y
sudo apt-get install -y ca-certificates curl gnupg lsb-release
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $DISTRO stable" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
sudo apt-get update -y
for package_name in docker-ce docker-ce-cli containerd.io docker-compose-plugin; do
  sudo apt-get install -y "$package_name"
done
getent group docker >/dev/null || sudo groupadd docker
sudo usermod -aG docker "$USER"

echo " "
echo "Updates completed"
read -s -n 1 -p "Press Enter to exit..."
exit