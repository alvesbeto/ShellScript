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

apt_refresh
sudo apt full-upgrade -y

ZSH_PACKAGES=(curl software-properties-common apt-transport-https build-essential dos2unix
  ubuntu-restricted-extras vim git git-flow zsh xclip fontconfig)
for package_name in "${ZSH_PACKAGES[@]}"; do
  sudo apt install -y "$package_name"
done

mkdir -p "$HOME/Downloads"
curl -fsSL -o "$HOME/Downloads/MesloLGS NF Regular.ttf" \
  https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf
curl -fsSL -o "$HOME/Downloads/MesloLGS NF Bold.ttf" \
  https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf
curl -fsSL -o "$HOME/Downloads/MesloLGS NF Italic.ttf" \
  https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf
curl -fsSL -o "$HOME/Downloads/MesloLGS NF Bold Italic.ttf" \
  https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf
sudo mv "$HOME"/Downloads/MesloLGS*.ttf /usr/share/fonts/
sudo fc-cache -f -v
fc-cache -f -v

chsh -s "$(command -v zsh)"
sudo chsh -s "$(command -v zsh)" "$(whoami)"

RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"

new_theme='ZSH_THEME="powerlevel10k/powerlevel10k"'
if grep -q "^ZSH_THEME=" ~/.zshrc; then
  sed -i.bak "/^ZSH_THEME=/c\\$new_theme" ~/.zshrc
else
  echo "$new_theme" >> ~/.zshrc
fi

echo "p10k configure" | xclip -selection clipboard

read -r -p $'\n\n\033[1;34mZsh with oh-my-zsh and powerlevel10k installed.\nChange your terminal profile to use the \033[31m"MesloLGS NF"\033[0m\033[1;34m font.\nRemember to run \033[31m"p10k configure"\033[0m\033[1;34m; it has been copied to the clipboard.\nPress [Enter] to continue...\033[0m'

exit
