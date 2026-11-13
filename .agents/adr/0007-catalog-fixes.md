---
type: Decision
title: "Catalog fixes"
description: "ROUTING RULE: Use this file before changing PHP, call_tool, or server completion. Do not load for an isolated Tool."
tags: [adr, php, server]
---

# ADR 0007: Catalog fixes

Status: accepted

Date: 2026-10-21

## Context

The catalog had calls to a nonexistent Git owner, empty variables, a fixed Wine prefix, and code after `exit`. PHP 8.0 and PHP 8.1 are out of support. `php8.sh` already installs PHP 8.5.

## Decision

- Install PHP 8.5 in `php8.sh` and `UbuntuServerInstall.sh` (desktop via `UbuntuBasedInstall.sh` → `php8.sh`).
- On the server, use `libapache2-mod-php8.5` and keep Apache.
- Write VirtualHost with `sudo tee` on port 80, without redirecting to HTTPS.
- End `UbuntuServerInstall.sh` without `reboot` and without Keycloak.
- Do not clone obsolete third-party `ultimate` repository URLs that return 404.
- Allow the `call_tool` function only in `UbuntuBasedInstall.sh`.
- Store the Wine prefix in `$HOME/.wine`.

## Consequences

- ADR 0002 accepts this single function.
- An agent does not reinstall PHP 8.0 or PHP 8.1.
- An agent does not restore `reboot` or the Keycloak block without an approved Spec.
