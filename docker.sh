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

DOCKER_DOWNLOAD_URL="https://download.docker.com"
DOCKER_APT_CHANNEL="stable"
DOCKER_PACKAGES=(
  docker-ce
  docker-ce-cli
  containerd.io
  docker-compose-plugin
  docker-buildx-plugin
  docker-ce-rootless-extras
)

if [[ -r /etc/os-release ]]; then
  # shellcheck source=/dev/null
  . /etc/os-release
fi

DOCKER_USER="$(id -un 2>/dev/null || echo "$USER")"

resolve_ubuntu_codename() {
  if [[ -n "${DISTRO:-}" ]]; then
    return 0
  fi

  if [[ -n "${UBUNTU_CODENAME:-}" ]]; then
    DISTRO="$UBUNTU_CODENAME"
    return 0
  fi

  if [[ -n "${VERSION_CODENAME:-}" ]]; then
    DISTRO="$VERSION_CODENAME"
    return 0
  fi

  if command -v lsb_release >/dev/null 2>&1; then
    DISTRO="$(lsb_release -cs 2>/dev/null || true)"
    if [[ -n "$DISTRO" ]]; then
      return 0
    fi
  fi

  if [[ -r /etc/lsb-release ]]; then
    # shellcheck source=/dev/null
    . /etc/lsb-release
    if [[ -n "${DISTRIB_CODENAME:-}" ]]; then
      DISTRO="$DISTRIB_CODENAME"
      return 0
    fi
  fi

  if [[ "${ID:-}" == ubuntu ]]; then
    DISTRO="noble"
    return 0
  fi

  echo "Could not detect the Ubuntu codename automatically."
  echo "Export DISTRO=<codename> (for example: jammy, noble) and run this script again."
  exit 1
}

if [[ "${ID:-}" != ubuntu && -z "${UBUNTU_CODENAME:-}" ]]; then
  echo "Ubuntu (or an Ubuntu derivative with UBUNTU_CODENAME in /etc/os-release) is required."
  exit 1
fi

resolve_ubuntu_codename

## Remove conflicting packages from older installs
sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

## Install prerequisites and configure Docker APT repository
sudo apt-get update -y
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL "$DOCKER_DOWNLOAD_URL/linux/ubuntu/gpg" -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
# shellcheck disable=SC2154
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] $DOCKER_DOWNLOAD_URL/linux/ubuntu $DISTRO $DOCKER_APT_CHANNEL" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
sudo apt-get update -y

for package_name in "${DOCKER_PACKAGES[@]}"; do
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "$package_name"
done

## Enable Docker daemon (systemd)
if command -v systemctl >/dev/null 2>&1; then
  sudo systemctl enable --now docker.service 2>/dev/null || true
fi

## Grant the invoking user access to the Docker socket
getent group docker >/dev/null || sudo groupadd docker
if ! id -nG "$DOCKER_USER" | grep -qw docker; then
  sudo usermod -aG docker "$DOCKER_USER"
fi

echo " "
echo "Updates completed"
echo "Docker repository codename: $DISTRO"
if id -nG "$DOCKER_USER" | grep -qw docker || groups "$DOCKER_USER" 2>/dev/null | grep -qw docker; then
  if sg docker -c 'docker version' >/dev/null 2>&1; then
    echo "Docker CLI can reach the daemon (docker group active for this check)."
  else
    echo "Docker is installed. If you see permission denied on docker.sock, log out and back in"
    echo "so group membership applies, or run: sg docker -c 'docker <command>'"
  fi
else
  echo "User $DOCKER_USER was added to the docker group; log out and back in to use Docker without sudo."
fi

read -s -n 1 -p "Press Enter to exit..."
exit