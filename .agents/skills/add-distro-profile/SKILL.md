---
type: Skill
name: add-distro-profile
title: "Create distro profile"
description: "ROUTING RULE: Use this skill to create a new distro profile. Do not load to create a Tool."
tags: [script, distro, scaffolding]
---

# Create distro profile

## Precondition

- Read `rules/01-architecture-patterns.md`.
- Choose the closest distro profile as the copy source.

## Copy source

- Ubuntu desktop (includes Mint): `UbuntuBasedInstall.sh`
- Debian desktop: `DebianBasedInstall.sh`
- Ubuntu server: `UbuntuServerInstall.sh`

## Steps

1. Copy the closest distro profile to a new file at the repository root.
2. Keep the root guard when the source has it.
3. Change APT codename, package list, and PHP version only in that file.
4. Do not extract a shared library.
5. Do not merge this profile with another distro profile.
6. Register the module in `CAPABILITY_MAP.md`.
7. Update `PRODUCT.md` and `TECH.md`.
8. Add curl and wget blocks to the README when the profile is public.
9. Run `bash -n` on the new file.

## Stop

- Stop and ask for approval before removing Apache, Nginx, or PHP.
- Stop and ask for approval before calling another Tool via the CDN.
