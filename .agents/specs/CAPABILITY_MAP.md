---
type: Specification
title: "Capability map"
description: "ROUTING RULE: Use this file before crossing more than one Script. Do not load this file for internal tweaks to a single Tool."
tags: [map, modules]
scope: "*.sh"
---

# Capability map

Each module is a Script at the repository root. There is no build cycle. Verification is `bash -n`.

| Module id | Script | Responsibility | Depends on |
|---|---|---|---|
| ubuntu-desktop | UbuntuBasedInstall.sh | Provisions Ubuntu desktop and derivatives (includes Linux Mint: `mintsources`, `mint-meta-codecs`, Snap/Flutter). | php-composer, docker, nvm-node, antares-feature-deb, apidog, claude-code, cursor-editor, zsh-shell, web-server-removal (remote call); Flatpak/FlatPark catalog |
| debian-desktop | DebianBasedInstall.sh | Provisions Debian desktop and configures Git. | — |
| ubuntu-server | UbuntuServerInstall.sh | Provisions Ubuntu server with Apache and MariaDB. | — |
| php-composer | php8.sh, composer.sh | Installs PHP and Composer. | — |
| docker | docker.sh, rmContainer.sh | Installs Docker and removes one container. | — |
| cursor-editor | cursor.sh | Installs Cursor. | — |
| windsurf-editor | windsurf.sh | Installs Windsurf. | — |
| zsh-shell | zsh.sh | Installs Zsh, Oh My Zsh, and Powerlevel10k. | — |
| ngrok | ngrok.sh | Installs ngrok and stores the token. | — |
| anydesk | anydesk.sh | Installs AnyDesk from the APT repository. | — |
| postman | postman.sh | Installs Postman under `/opt/Postman` (tarball; profiles use Flatpak `com.getpostman.Postman`). | — |
| apidog | apidog.sh | Installs Apidog via official `.deb` zip (latest). | — |
| claude-code | claude-code.sh | Installs Claude Code via APT repository `stable`. | — |
| nvm-node | nvm.sh | Installs nvm (nvm-sh) and Node.js LTS via `nvm install --lts`; Yarn via Corepack. | — |
| antares-feature-deb | antares-feature-deb.sh | Downloads pre-built Antares `.deb` from Google Drive and installs with `apt`. | — |
| wine | wine.sh | Installs Lutris and WineHQ. | — |
| xampp | XamppInstall.sh | Installs XAMPP 5.6.40 (standalone installer; not called by the desktop profile). | — |
| web-server-removal | removeApacheNginx.sh | Removes Apache and Nginx. | — |

Reading order: independent Tool first, then the distro profile that calls it.

`ubuntu-desktop` calls `php8.sh`, `docker.sh`, `removeApacheNginx.sh`, `apidog.sh`, `claude-code.sh`, `cursor.sh`, `nvm.sh`, `antares-feature-deb.sh`, and `zsh.sh` via `call_tool`. The local file takes priority. Fallback CDN is `alvesbeto/ShellScript@master`.
