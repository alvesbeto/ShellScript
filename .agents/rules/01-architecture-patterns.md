---
type: Rule
title: "Architecture patterns"
description: "ROUTING RULE: Use this file before creating, splitting, or extracting a Script. Do not load this file to fix syntax only."
tags: [architecture, script]
scope: "*.sh"
---

# Architecture patterns

The repository does not use layers, DDD, MVC, or Clean Architecture.

## Flat catalog

- Place each Script at the repository root.
- Create one Script per Tool.
- Create one Script per distro profile.
- Do not extract a shared library.
- Keep linear flow in the Tool.
- Use `call_tool` only in `UbuntuBasedInstall.sh`. See ADR 0007.

## Dependency direction

- A distro profile may call a Tool.
- A Tool does not call a distro profile.
- `call_tool` runs the local file when it exists.
- `call_tool` uses the CDN when the local file does not exist.

## Patterns in use

- Root guard: the Script exits when `EUID` is 0. See ADR 0003.
- Per-file strategy: each distro has its own distro profile.
- Repeated skeleton: distro profiles copy the same APT sequence.
- Interactive input: `read` collects codename, token, or domain.
- Positional argument: `rmContainer.sh` requires the container ID in `$1`.

## Forbidden in this architecture

- Do not merge distro profiles into a single Script.
- Do not introduce `set -euo pipefail` in an existing Script without approval.
- Do not move a Script into a subfolder.
