---
type: Skill
name: sdd-workflow
title: "SDD workflow"
description: "ROUTING RULE: Use this skill when the request requires a Spec. Do not load for syntax-only Script tweaks."
tags: [sdd, spec, gate]
---

# SDD workflow

Operate in phases. Do not advance without the current phase gate.

Store artifacts in `.agents/specs/`.

## Phase 0 — Capability Map

Run this phase only when the request combines independent capabilities.

- Update `.agents/specs/CAPABILITY_MAP.md`.
- Define module id, responsibility, and dependency.
- Ask for human approval of the map.
- End the turn. Do not write the Spec in this turn.

Skip this phase when the request covers a single module.

## Phase 1 — Specify

- Copy `.agents/specs/templates/feature-spec-template.md`.
- Save the Spec to `.agents/specs/features/<module-id>.md`.
- Fill Objective, Scope, Contracts, Tests, and Boundaries.
- List assumptions and open points at the end of the Spec.

STOP GATE:

- Save the Spec.
- Summarize open points.
- Ask for human approval.
- End the turn.
- Do not plan implementation in this turn.
- Do not write code in this turn.

## Phase 2 — Plan

Run this phase only after Spec approval.

- Order work by map dependency.
- Save the plan to `.agents/specs/features/<module-id>-plan.md`.
- Record risk and the verification point for each step.

## Phase 3 — Tasks

- Break the plan into atomic tasks.
- Limit each task to about 5 files.
- Record the verification command in each task.
- Offer `PROJECT_LOG.md` and `DECISIONS.md` when the feature crosses several Scripts.
- Use `.agents/specs/templates/project-log-template.md` for the log.

## Phase 4 — Implement and Sync

Run this phase only after plan and task approval.

- Implement in task order.
- Run `bash -n` on each changed Script.
- Update `PRODUCT.md` and `TECH.md` in the same delivery.
- Update the Spec when the contract changes.
