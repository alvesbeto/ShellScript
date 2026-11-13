---
type: Specification
title: "Project log template"
description: "ROUTING RULE: Use this file as a copy when opening a long-feature PROJECT_LOG. Do not load this file for a single-file Tool."
tags: [template, log]
scope: "specs/features/**"
---

# PROJECT_LOG: [module-id]

Record the latest checkpoint at the top.

## YYYY-MM-DD: [checkpoint]

- Done: record the completed step.
- Files: list paths.
- Verification: record the command and result.
- Discarded: record the path that will not be repeated.
- Next: record the next approved step.

## Local decisions

Record feature decisions in `DECISIONS.md` next to this log.

Do not duplicate structural ADRs here. Point to the ADR in `.agents/adr/`.
