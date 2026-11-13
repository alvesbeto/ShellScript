---
type: Decision
title: "Flat Script catalog"
description: "ROUTING RULE: Use this file before extracting a library or moving a Script. Do not load this file to fix syntax."
tags: [adr, architecture, script]
---

# ADR 0002: Flat Script catalog

Status: accepted

Date: 2026-10-21

## Context

Installers live at the repository root. There is no shared function. There is no code subfolder. Distro profiles repeat the same APT skeleton.

## Decision

- Keep one Script per Tool.
- Keep one Script per distro profile.
- Keep linear flow in the Tool.
- Do not extract a shared library.
- Copy the closest distro profile when creating another profile.

## Consequences

- A skeleton fix requires editing each affected distro profile.
- The agent does not refactor the catalog into a library without an approved Spec.
- ADR 0007 allows the `call_tool` function in `UbuntuBasedInstall.sh`.
