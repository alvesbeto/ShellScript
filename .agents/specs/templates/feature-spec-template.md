---
type: Specification
title: "Feature Spec template"
description: "ROUTING RULE: Use this file as a copy when creating a feature Spec. Do not load this file during implementation."
tags: [template, spec]
scope: "specs/features/**"
---

# Spec: [module-id]

Status: draft

## Objective

Record the operator-visible outcome. Record the success criterion.

## Scope

- Includes: list the Scripts.
- Excludes: list what stays out of scope.

## Assumptions

- List each assumption as one item.
- Stop and ask when an assumption changes the contract.

## Commands

- Syntax: `bash -n <Script>`
- Optional lint: `shellcheck <Script>`

## Contracts

- Input: argument, `read`, or none.
- Output: package, file, or service.
- New URL: ask for approval before recording.

## Tests

- Run `bash -n` on each Script in the Spec.
- Do not run the Installer.
- Record the expected syntax outcome.

## Boundaries

- Always: follow `rules/00-global-boundaries.md`.
- Ask first: APT repository, new URL, package removal, README contract.
- Never: implement this Spec in the turn where it was created.

## Acceptance criteria

- List observable conditions.
- One condition per item.

## Open points

- List each unanswered point.
- Remove the item only after a human answer.

STOP GATE: save this file. Summarize open points. Ask for approval. End the turn.
