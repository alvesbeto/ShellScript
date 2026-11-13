---
type: Rule
title: "Global boundaries"
description: "ROUTING RULE: Use this file at the start of any task. Do not load this file when consulting a single ADR only."
tags: [boundaries, commands]
scope: "**"
---

# Global boundaries

The repository is a catalog of Bash Scripts. Each Script installs software on Debian-family Linux.

## ALWAYS DO

- Consult `.agents/index.md` before searching the repository.
- Follow patterns in `01-architecture-patterns.md`.
- Run `bash -n` on each changed Script before finishing.
- Update `specs/PRODUCT.md` and `specs/TECH.md` in the same delivery when the design changes.
- Preserve the root guard on Scripts that already have it.
- Use `$HOME` or `$USER_HOME` in new user paths.

## ASK FIRST

- Change package removal, purge, or permanent system state.
- Add an external dependency, APT repository, or download URL.
- Change the CI pipeline or infrastructure file.
- Change the invocation contract in the README.
- Run a Script on this machine.
- Add the root guard to a Script that currently accepts root.

## NEVER DO

- Write a feature that changes more than one Script without an approved Spec.
- Remove the root guard to work around a failure.
- Delete a test or ignore a `bash -n` failure to force a green conclusion.
- Expose a token, password, or key.
- Edit third-party trees under `/opt` or package cache.
- Go from Spec to implementation in the same turn.
- Replace the `.cursor` and `.claude` symlinks with directories.
- Store a secret inside a Script.

## Commands

- Syntax: `bash -n <Script>`
- Optional lint: `shellcheck <Script>`
- Do not run an Installer as verification.

## Terms

- Script: executable `.sh` file at the repository root.
- Tool: Script that installs one program.
- Distro profile: Script that provisions a desktop or a server.
- Root guard: block that exits the Script when `EUID` is 0.
- APT: Debian package manager.
- CDN: jsDelivr, used for remote invocation.
