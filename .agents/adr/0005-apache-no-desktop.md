---
type: Decision
title: "Apache on desktop and server"
description: "ROUTING RULE: Use this file before changing Apache, Nginx, or their removal. Do not load this file to install an unrelated Tool."
tags: [adr, apache, nginx, php]
---

# ADR 0005: Apache on desktop and server

Status: accepted

Date: 2026-10-21

## Context

`php8.sh` stops and removes Apache after installing PHP. `removeApacheNginx.sh` stops Apache and Nginx and removes Nginx and Apache packages. `UbuntuServerInstall.sh` installs Apache, enables modules, and opens UFW profile `Apache Full`. The old rule in `.cursor/rules/remove-apache-nginx.mdc` cited `removeApache.sh`. The local file is `removeApacheNginx.sh`.

## Decision

- On desktop, PHP installation removes Apache.
- `removeApacheNginx.sh` removes Apache and Nginx.
- On the server, `UbuntuServerInstall.sh` installs and keeps Apache.
- Do not apply desktop removal to the server distro profile.
- Do not rename `removeApacheNginx.sh` without an approved Spec.

## Consequences

- `UbuntuBasedInstall.sh` calls `removeApacheNginx.sh`.
- The agent keeps that filename.
