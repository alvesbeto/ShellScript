---
type: Rule
title: "Script validation"
description: "ROUTING RULE: Use this file before finishing an edit on a Script. Do not load this file to write a Spec."
tags: [test, bash, validation]
scope: "*.sh"
---

# Script validation

The repository has no test suite. The repository has no CI.

## Mandatory check

- Run `bash -n <Script>` on each changed Script.
- Fix syntax failures before finishing.
- Do not ignore a `bash -n` failure.

## Optional check

- Run `shellcheck <Script>` when the command exists on the system.
- Record `shellcheck` warnings in the delivery. Do not block delivery for an old warning.

## Forbidden

- Do not run an Installer to validate an edit.
- Do not use `sudo` for verification.
- Do not run `curl | sh` against this machine.
- Do not remove the root guard to get a green run.

The 2026-10-21 audit ran `bash -n` on all 17 Scripts. All passed syntax checks.
