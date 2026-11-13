---
type: Decision
title: "Root guard"
description: "ROUTING RULE: Use this file before changing the root guard. Do not load this file to validate syntax."
tags: [adr, root, security]
---

# ADR 0003: Root guard

Status: accepted

Date: 2026-10-21

## Context

Most Scripts exit when `EUID` is 0. The operator uses `sudo` only on APT commands. Four Scripts do not have this guard.

## Decision

- Preserve the root guard on Scripts that already have it.
- Copy the guard from `php8.sh` in a new Tool.
- Treat as exceptions: `composer.sh`, `removeApacheNginx.sh`, `rmContainer.sh`, `UbuntuServerInstall.sh`.
- Ask for approval before adding or removing the guard on those four Scripts.

## Consequences

- A new Tool rejects execution as root.
- The agent does not remove the guard to work around a failure.
