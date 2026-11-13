---
type: Decision
title: "Cursor installation channel"
description: "ROUTING RULE: Use this file before changing `cursor.sh`. Do not load this file for other Tools."
tags: [adr, cursor]
---

# ADR 0006: Cursor installation channel

Status: accepted

Date: 2026-10-21

## Context

An old rule in `.cursor/rules/cursor_script_terminal_fix.mdc` described a `setsid` wrapper in `/usr/local/bin/cursor`. Current `cursor.sh` does not install that wrapper.

The Script calls `https://cursor.com/api/download?platform=linux-x64&releaseTrack=stable`. The operator chooses `.deb` package or AppImage via GearLever. The Script requires `/etc/debian_version` and installs `libfuse2` and `fuse3`.

The `.deb` branch had URL `https://chave.gpg.url` and moved `/etc/apt/trusted.gpg`. That sequence was removed on 2026-10-21.

## Decision

- Keep both channels: `.deb` package and AppImage.
- Do not reintroduce the `setsid` wrapper without an approved Spec.
- Install the `.deb` package with `wget` and `dpkg`. Do not change `/etc/apt/trusted.gpg`.

## Consequences

- The terminal no longer depends on the old wrapper.
- API read failure exits `cursor.sh` with status 1.
- `flatpak remote-add` does not take `-y`.
