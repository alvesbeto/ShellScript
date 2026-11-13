---
type: Decision
title: "jsDelivr CDN"
description: "ROUTING RULE: Use this file before changing invocation URLs. Do not load to edit APT commands only."
tags: [adr, cdn, distribution]
---

# ADR 0004: jsDelivr CDN

Status: accepted

Original decision date: 2024-12-27

Recorded: 2026-10-21

## Context

GitHub raw content returned 429. Scripts stopped working via direct `curl` and `wget` to that host. The old rule was migrated from `.cursor/rules/github-rate-limit-solution.mdc`.

## Decision

- Publish primary invocation through the jsDelivr CDN.
- Use format `https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/<Script>`.
- Keep `curl -fsSL` and `wget -O -` in the README.
- Run that URL with `bash -c`. `/bin/sh` is dash and rejects `[[`.
- Do not change `@master` without approval. The local Git branch is `main`.

## Consequences

- The operator runs the Script without cloning the repository.
- `UbuntuBasedInstall.sh` calls `alvesbeto/ShellScript@master` through the `call_tool` function.
