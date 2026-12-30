---
type: Specification
title: "Catalog behavior"
description: "ROUTING RULE: Use this file before changing operator-visible behavior. Do not load for Bash syntax only."
tags: [product, behavior]
scope: "*.sh"
---

# Product

The operator provisions Debian-family Linux. The operator runs a Script at the repository root or via the CDN, without cloning the repository.

## Flows

1. The operator copies the curl or wget block from the README.
2. The Script rejects root when it has a root guard.
3. The Script prompts for codename, token, Git user, or domain when the Tool requires input.
4. The Script installs packages with `sudo`.
5. The Script waits for a keypress and exits. `UbuntuServerInstall.sh` does not reboot the machine.

## Operator inputs

- `docker.sh` targets Ubuntu or derivatives (`UBUNTU_CODENAME`). Codename: `DISTRO` override, then `UBUNTU_CODENAME`, `VERSION_CODENAME`, `lsb_release -cs`, `/etc/lsb-release`. Starts the Docker service, adds the invoking user to group `docker`, and verifies access with `sg docker` when possible.
- `ngrok.sh` asks for the token. The Script does not store a default active token.
- `DebianBasedInstall.sh` does not collect or store Git identity (install-only).
- `cursor.sh` downloads the stable `.deb` from the Cursor API and updates with `apt install` (without removing the previous install).
- `UbuntuServerInstall.sh` asks for the domain. An empty domain exits the Script.
- `rmContainer.sh` requires the container ID in `$1` and uses `sg docker` when the user is in group `docker` but the shell session is not.
- `DebianBasedInstall.sh` installs Docker Engine from the official Debian APT repository with the same package set and daemon/group steps as `docker.sh`.

## Behavior by group

- Desktop profile: updates APT in a few rounds, adds repositories, iterates `PROGRAMAS_PARA_INSTALAR` with one `sudo apt install <package> -y` per item, and downloads `.deb` files (one `apt install` per file).
- `php8.sh`: installs PHP 8.5 and removes Apache.
- `UbuntuServerInstall.sh`: installs PHP 8.5, Apache, and MariaDB. The Script keeps Apache.
- `removeApacheNginx.sh`: stops Apache and Nginx and removes packages in a single `apt remove`.
- `anydesk.sh` and desktop profiles that include it follow `deb.anydesk.com/howto.html`.
- `postman.sh`: extracts Postman to `/opt/Postman` (legacy); `UbuntuBasedInstall.sh` installs `com.getpostman.Postman` via Flatpak.
- `apidog.sh`: installs Apidog from the official `.deb` zip (no Flathub Flatpak).
- `claude-code.sh`: installs `claude-code` from Anthropic's stable APT repository.
- `UbuntuBasedInstall.sh`: Flatpak catalog (Postman, VS Code, Termius, FileZilla, Steam, Spotify, Discord, ATLauncher, LM Studio, OBS, Telegram, OpenCode, Bruno) and FlatPark (Antigravity + Antigravity IDE); LibreOffice outside the catalog; covers Linux Mint in the same script.
- `zsh.sh`: sets Zsh as the shell and copies `p10k configure` to the clipboard.
- `wine.sh`: `resolve_wine_codename` (optional `WINE_CODENAME` or `DISTRO`, else the same chain as `docker.sh`); WineHQ `.sources` falls back to `noble` when the URL is missing. Creates a 32-bit Wine prefix in `$HOME/.wine`.

## Acceptance criteria for the current catalog

- The README shows curl and wget with `bash -c` for UbuntuBasedInstall, docker, cursor, and ngrok.
- The public URL uses `cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/`.
- A Script with a root guard exits when `EUID` is 0.
- `bash -n` passes on each changed Script.

## Outside active behavior

- `UbuntuServerInstall.sh` does not install Keycloak or clone an application repository.
- XAMPP: only `XamppInstall.sh` (5.6.40); the desktop profile does not install or call that script.
- `nvm.sh`: NVM in `~/.nvm`, active Node LTS, block in `.bashrc` and `.zshrc`; removes APT `nodejs` if present.
- `antares-feature-deb.sh`: downloads a pre-built Antares `.deb` (feature/runCommandAtLine build) from Google Drive, removes any installed `antares` package, and installs via `apt`. No local Node/electron-builder build. `UbuntuBasedInstall.sh` still calls it after `nvm.sh` on the desktop profile (order only; Antares no longer depends on nvm).
