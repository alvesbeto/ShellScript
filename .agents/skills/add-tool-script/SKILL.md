---
type: Skill
name: add-tool-script
title: "Create Tool"
description: "ROUTING RULE: Use this skill to create a new Tool at the repository root. Do not load to edit a distro profile."
tags: [script, tool, scaffolding]
---

# Create Tool

## Precondition

- Read `rules/02-tech-stack-conventions.md`.
- Confirm program name and source URL with a human when the URL is new.

## Steps

1. Create `<Name>.sh` at the repository root.
2. Set shebang `#!/usr/bin/env bash`.
3. Copy the root guard from `php8.sh`.
4. Declare URLs and input in the VARIABLES block.
5. Prompt for secrets with `read`. Do not store secrets in the Script.
6. Install via APT, `.deb` package, or official file. Pick one channel only.
7. End with `read -s -n 1` and `exit`.
8. Add curl and wget CDN blocks to the README.
9. Use URL `https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/<Name>.sh`.
10. Update `CAPABILITY_MAP.md`, `PRODUCT.md`, and `TECH.md`.
11. Run `bash -n <Name>.sh`.

## README contract

```bash
bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/<Name>.sh)"
```

```bash
bash -c "$(wget https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/<Name>.sh -O -)"
```

## Stop

- Stop and ask for approval before adding a new APT repository.
- Stop and ask for approval before changing `@master`.
