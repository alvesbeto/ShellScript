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

USER_HOME=$HOME
NVM_VERSION="v0.40.3"
NVM_INSTALLER_URL="https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh"
export NVM_DIR="${USER_HOME}/.nvm"

NVM_BLOCK='export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"'

apt_refresh() {
  sudo apt update -y
  if [ -f /usr/bin/pkcon ]; then
    sudo pkcon update -y
  fi
}

ensure_nvm_block_in_profile() {
  local profile_file="$1"
  touch "$profile_file"
  if ! grep -q 'NVM_DIR' "$profile_file" 2>/dev/null; then
    printf '\n# nvm\n%s\n' "$NVM_BLOCK" >>"$profile_file"
  fi
}

remove_apt_node_if_present() {
  if dpkg -l nodejs 2>/dev/null | grep -q '^ii'; then
    sudo apt remove -y nodejs npm 2>/dev/null || true
    sudo apt autoremove -y
  fi
  sudo rm -f /etc/apt/sources.list.d/nodesource.list /etc/apt/sources.list.d/yarn.list 2>/dev/null || true
}

NVM_PACKAGES=(curl wget git ca-certificates build-essential)
for package_name in "${NVM_PACKAGES[@]}"; do
  sudo apt install "$package_name" -y
done

apt_refresh
remove_apt_node_if_present

curl -fsSL "$NVM_INSTALLER_URL" | PROFILE="${USER_HOME}/.bashrc" bash

ensure_nvm_block_in_profile "${USER_HOME}/.bashrc"
ensure_nvm_block_in_profile "${USER_HOME}/.zshrc"

# shellcheck source=/dev/null
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"

nvm install --lts
nvm alias default 'lts/*'
nvm use default

corepack enable
corepack prepare yarn@stable --activate

echo " "
echo "nvm ${NVM_VERSION}"
echo "Node $(node -v)"
echo "npm $(npm -v)"
echo "yarn $(yarn -v 2>/dev/null || echo 'n/a')"
echo " "
echo "Installation complete. Open a new terminal or run: source ~/.nvm/nvm.sh"
read -s -n 1 -p "Press Enter to exit..."
exit
