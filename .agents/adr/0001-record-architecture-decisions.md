---
type: Decision
title: "Record architecture decisions"
description: "ROUTING RULE: Use this file before creating or superseding an ADR. Do not load this file to edit a Script."
tags: [adr, process]
---

# ADR 0001: Record architecture decisions

Status: accepted

Date: 2026-10-21

## Context

The repository had no decision log. Old rules lived in `.cursor/rules/*.mdc`.

## Decision

- Record each structural decision in `.agents/adr/`.
- Number files with four digits.
- Do not delete an accepted ADR.
- Mark a superseded ADR with status `superseded`.
- Point to the new ADR from the old one.

## Consequences

- The agent reads `adr/index.md` before changing a decision.
- The agent creates a new ADR when the decision changes.
- Old `.mdc` rules do not return to `.cursor/rules/`.
