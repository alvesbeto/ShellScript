---
type: Document
title: "Agent entry"
description: "ROUTING RULE: Read this file at the start of every task in this repository. Do not load full specs from here."
tags: [entry, boundaries]
---

# AGENTS

Read [index.md](index.md) before searching the repository.

Load only the file the task requires.

`.cursor` and `.claude` are symlinks to `.agents`. Do not replace those symlinks with directories.

## ALWAYS DO

- Consult `.agents/index.md` before searching the repository.
- Follow the architecture in `rules/01-architecture-patterns.md`.
- Run `bash -n` on each changed Script before finishing.
- Update `specs/PRODUCT.md` and `specs/TECH.md` in the same delivery when the design changes.

## ASK FIRST

- Change package removal, purge, or permanent system state.
- Add an external dependency, APT repository, or download URL.
- Change the invocation contract in the README.
- Run a Script on this machine.

## NEVER DO

- Write a feature that changes more than one Script without an approved Spec.
- Remove the root guard to work around a failure.
- Expose a token, password, or key.
- Edit third-party trees under `/opt` or package cache.
- Go from Spec to implementation in the same turn.
- Replace the `.cursor` and `.claude` symlinks with directories.

## Commands

- Syntax: `bash -n <Script>`
- Optional lint: `shellcheck <Script>`

Operational detail is in [rules/00-global-boundaries.md](rules/00-global-boundaries.md).
