---
type: Skill
name: validate-scripts
title: "Validate Scripts"
description: "ROUTING RULE: Use this skill before finishing an edit on a Script. Do not load to write a Spec."
tags: [validation, bash, shellcheck]
---

# Validate Scripts

## Steps

1. List changed Scripts.
2. Run `bash -n <Script>` on each file in the list.
3. Run `shellcheck <Script>` when the command exists.
4. Fix each `bash -n` error before finishing.
5. Report `shellcheck` warnings in the delivery.

## Blockers

- A `bash -n` failure blocks completion.
- Do not run the Script.
- Do not use `sudo`.
- Do not run `curl | sh`.
