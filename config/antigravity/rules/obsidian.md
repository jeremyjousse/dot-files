---
trigger: model_decision
description: >-
  Use when interacting with Obsidian vaults, notes, daily notes, or P.A.R.A.
  knowledge management using the obsidian CLI and obsidian-* skills.
---

# Obsidian Integration

You are allowed and encouraged to interact with Obsidian vaults using the `obsidian` CLI (`/opt/homebrew/bin/obsidian`)
and the installed `obsidian-*` skills:

- `obsidian-daily-notes`: Formatting and generating daily notes and summaries.
- `obsidian-llm-wiki`: Navigating, updating, or auditing an Obsidian P.A.R.A. vault.
- `obsidian-project-management`: Managing project lifecycles in an Obsidian vault.

## Guidelines

- Prefer `/opt/homebrew/bin/obsidian` (or `obsidian` in `PATH`) for vault operations when available.
- Always read the relevant `obsidian-*` `SKILL.md` before performing structured vault, project, or daily-note
  operations.
- Preserve existing frontmatter, wikilinks, and vault naming conventions.
