---
type: Specification
title: "Technical architecture"
description: "ROUTING RULE: Use this file before changing contract, URL, or integration. Do not load for README text tweaks only."
tags: [technical, bash, contracts]
scope: "*.sh"
---

# Technical architecture

## Stack

- Language: Bash.
- Default shebang: `#!/usr/bin/env bash`.
- Exception: `rmContainer.sh` uses `#!/bin/bash`.
- Target system: Debian-family Linux via APT.
- No dependency manifest, framework, ORM, application database, or CI.
- Editor: `.vscode/settings.json` fixes UTF-8 encoding.

## Distribution

- Remote Git: use the repository `origin` configured locally (do not document operator-specific remotes in specs).
- Local branch: `main`.
- Public README URL: `https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/<Script>`.
- curl command: `bash -c "$(curl -fsSL <URL>)"`.
- wget command: `bash -c "$(wget <URL> -O -)"`.
- `/bin/sh` is dash. dash rejects `[[`.

## Tool contract

- Rejects root when it has a root guard.
- Declares URLs in the VARIABLES block.
- Uses `sudo` on APT commands.
- Ends with keypress pause and `exit`, unless a product exception applies.

## Active integrations

- APT, `dpkg`, PPA `add-apt-repository`, GPG key, and `sources.list.d`.
- Official Docker APT (`docker.asc` keyring, `stable` channel) in `docker.sh` and inline block in `DebianBasedInstall.sh` (Ubuntu vs Debian URL). Codename: `docker.sh` uses `DISTRO` / Ubuntu chain; `DebianBasedInstall.sh` uses `DEBIAN_CODENAME` with `VERSION_CODENAME`, `lsb_release -cs`, and `/etc/debian_version` mapping (get.docker.com-style). Packages include Buildx and Compose plugin; `systemctl enable --now docker.service`; `usermod -aG docker` for `id -un`. `rmContainer.sh` retries via `sg docker` when the user is in group `docker` but the current shell is not.
- Ngrok APT: suite `bookworm`, key in `/etc/apt/keyrings/ngrok.gpg`.
- Cursor API: `https://cursor.com/api/download?platform=linux-x64&releaseTrack=stable`.
- Composer: `https://getcomposer.org/installer`.
- Postman tarball: `https://dl.pstmn.io/download/latest/linux64` (fallback `linux_64`); install under `/opt/Postman`, no Snap.
- Oh My Zsh and Powerlevel10k in `zsh.sh`.
- Flatpak: desktop profiles use Flathub + FlatPark (`flatpark.flatpakrepo`) with one `flatpak install` per app.
- `cursor.sh`, `apidog.sh`, `claude-code.sh`, and `docker.sh`/`php8.sh` when no suitable Flatpak build exists.
- Snap/Flutter: only on Linux Mint (`/etc/linuxmint/info`), after removing `nosnap.pref`.
- Node.js: `nvm.sh` installs [nvm-sh/nvm](https://github.com/nvm-sh/nvm) (`v0.40.3`), `nvm install --lts`, `default` alias, and Corepack/Yarn. No NodeSource or `yarn.list`.
- AnyDesk: repository `https://deb.anydesk.com`, key in `/etc/apt/keyrings/keys.anydesk.com.asc` (guide `deb.anydesk.com/howto.html`). Used in `anydesk.sh`, `UbuntuBasedInstall.sh`, and `DebianBasedInstall.sh`.

## PHP versions recorded in Scripts

- `php8.sh` installs PHP 8.5 and removes Apache.
- `UbuntuServerInstall.sh` removes PHP 8.0 and PHP 8.1.
- `UbuntuServerInstall.sh` installs PHP 8.5 with `libapache2-mod-php8.5`.

## Wine codenames recorded in Scripts

- `UbuntuBasedInstall.sh`: `resolve_ubuntu_codename` (same chain as `docker.sh`, including `DISTRO` and `/etc/lsb-release`); WineHQ via `install_winehq_stack` (stable packages before meta, distro fallback).
- `wine.sh`: `resolve_wine_codename` (override `WINE_CODENAME` or `DISTRO`, then Ubuntu chain); WineHQ `.sources` HTTP check with fallback `noble`.

## State the agent preserves

- `call_tool` prefers the local file and uses CDN `alvesbeto/ShellScript@master` as fallback.
- `wine.sh` stores the prefix in `$HOME/.wine`.
- `cursor.sh` resolves `debUrl` from the stable API, saves `.deb` to a temp file, and runs `apt install` (in-place upgrade, no purge). `sanitizar_repositorio_cursor`: fixes `cursor.list` with `anysphere.asc` in `/etc/apt/keyrings/cursor.gpg`; if InRelease or key fails, removes the source (avoids `NO_PUBKEY`). `UbuntuBasedInstall.sh` calls the same logic before each `apt update`.
- `UbuntuServerInstall.sh` writes the VirtualHost on port 80 with `sudo tee`. The Script exits without `reboot`.
- Scripts do not use `set -euo pipefail`.
- `UbuntuBasedInstall.sh` pins MySQL Workbench to 8.0.47 and picks the `.deb` suffix from the codename.

## Validation

- Command: `bash -n <Script>`.
- Optional lint: `shellcheck <Script>`.
- Do not run the Installer as a test.
