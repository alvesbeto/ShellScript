---
type: Rule
title: "Bash and APT conventions"
description: "ROUTING RULE: Use this file before editing a `.sh` file. Do not load this file to write a Spec."
tags: [bash, apt, conventions]
scope: "*.sh"
---

# Bash and APT conventions

## Shebang

- New Scripts use `#!/usr/bin/env bash`.
- `rmContainer.sh` uses `#!/bin/bash`. Preserve that shebang.

## Root guard

Copy this block for a new Tool:

```bash
if [[ $EUID -eq 0 ]]; then
  clear
  echo "                       !!! WARNING !!!"
  echo "              DO NOT run this script as root!"
  echo "              Press any key to exit..."
  read -s -n 1 -p " "
  exit
fi
```

Scripts without a root guard: `composer.sh`, `removeApacheNginx.sh`, `rmContainer.sh`, `UbuntuServerInstall.sh`.

Do not add the root guard to those four Scripts without approval.

## Script shape

- Write operator-facing messages in English.
- Declare URLs and input in the `# ----------------------------- VARIABLES ----------------------------- #` block.
- Mark each step with a `##` comment.
- End a new Tool with `read -s -n 1` and `exit`.
- Prompt for secrets with `read`. Do not store secrets in the Script.
- Use `sudo` on APT commands. The Script itself rejects root when it has a root guard.
- Update the APT index after adding an APT repository.

## Paths

- Use `$HOME` or `$USER_HOME`.
- Do not hardcode a `/home/<user>` path.

## Public invocation

The README publishes this format:

`bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/<Script>)"`

- Run the Script with `bash`. `/bin/sh` is dash and rejects `[[`.
- Do not change `@master` without approval. The local Git branch is `main`.
