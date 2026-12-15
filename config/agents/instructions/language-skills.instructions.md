---
applyTo: "**"
---

# Language & Domain Skill Loading Gate

Before creating, editing, or reviewing stack-specific files, load the matching skill (`SKILL.md`) via the `skill` tool
(or read `~/.agents/skills/<name>/SKILL.md` in harnesses without a `skill` tool) unless already loaded in this
session:

| File / Manifest Pattern | Mandatory Pre-Edit Skill | Stage 4 / PR Review Skill |
| --- | --- | --- |
| `*.rs`, `Cargo.toml` | `rust-best-practices` | `rust-senior-review` (plus `rust-best-practices`) |
| `*.svelte`, `*.ts`, `*.js`, `*.css`, `tauri.conf.json` | `frontend-best-practices` | `frontend-senior-review` (plus `frontend-best-practices`) |
| `*.py`, `pyproject.toml`, `uv.lock` | `python-best-practices` | `python-best-practices` |
| Technical `*.md` docs (`README.md`, ADRs, changelogs, guides) | `documentation-best-practices` | `documentation-best-practices` |

## Precedence & Scope

- **Project `AGENTS.md` Wins**: Follow repo-mandated layout or convention rules in root `AGENTS.md`; apply skill
  patterns everywhere else and note divergences briefly.
- **No Unloaded Stack Edits**: Never write or review non-trivial code in a mapped stack before loading its skill.
- **Exemptions**: Skip `documentation-best-practices` for AI prompt/skill/instruction files (`SKILL.md`,
  `*.instructions.md`, agent/command prompts) unless technical prose rules are requested.
