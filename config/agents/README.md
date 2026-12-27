# Centralized AI Agents Configuration

Single source of truth for shared AI coding assistant skills and universal operational instructions, shared across
**OpenCode**, **Pi Coding Agent**, and **GitHub Copilot CLI**.

## Directory Structure

- **`instructions/`**: Universal operational rules formatted with `applyTo: "**"` (`*.instructions.md`):
  - `sdlc-framework.instructions.md`: 5-stage SDLC workflow lifecycle (plus optional Stage 0 discovery) from issue
    refinement to pull request review.
  - `minimalist-engineering.instructions.md`: Senior minimalist engineering standards (6-step reuse ladder, safety
    floor, `shortcut:` tracking, skipped/deferred disclosure, terse communication, Markdown hygiene).
  - `language-skills.instructions.md`: Mandatory pre-edit and pre-review skill-loading gate mapping file extensions and
    manifests to stack/domain skills.
- **`skills/`**: Domain and workflow skills following the Agent Skills specification (`SKILL.md`), auto-discovered
  natively by OpenCode, Pi, and GitHub Copilot CLI:
  - **SDLC & Review**: `issue-discovery/`, `review-user-story/`, `sdlc-develop/`, `code-review/`, `sdlc-pr/`,
    `review-pr/`, `analyze-pr/`.
  - **Audit & Maintenance**: `repo-audit/`, `repo-bootstrap/`, `tech-debt/`, `update-dependencies/`.
  - **Language & Craft**: `documentation-best-practices/`, `frontend-best-practices/`, `frontend-senior-review/`,
    `github/`, `obsidian-daily-notes/`, `obsidian-llm-wiki/`, `obsidian-project-management/`,
    `obsidian-vault-curation/`, `python-best-practices/`, `rust-best-practices/`, `rust-senior-review/`,
    `code-quality-analyzer/`.

## Multi-Harness Sync & Symlink Topology (`bootstrap.sh`)

`bootstrap.sh` mirrors this folder into `~/.agents/` (`sync_config_folder`, replacing any legacy symlink and deleting
unmanaged entries via `rsync --delete`) and wires each AI coding harness to canonical resources and harness-specific
extensions:

| Resource | Canonical Hub (`~/.agents/`) | OpenCode (`~/.config/opencode/`) | Pi Coding Agent (`~/.pi/agent/`) | GitHub Copilot CLI (`~/.copilot/`) |
| --- | --- | --- | --- | --- |
| **Skills** | `~/.agents/skills/<name>` | Auto-discovered from `~/.agents/skills/` | Auto-discovered (`~/.agents/skills/`) | Auto-discovered (`~/.agents/skills/`) |
| **Instructions** | `~/.agents/instructions/` | `instructions` in `opencode.jsonc` | `AGENTS.md` (`sdlc-framework` + `language-skills`) + `APPEND_SYSTEM.md` | `~/.copilot/instructions/*.instructions.md` |
| **Commands / Prompts** | N/A | `~/.config/opencode/commands` (`config/opencode/commands/`) | `~/.pi/agent/prompts` (`config/pi/prompts/`) | Native skills (`/<skill-name>`) |
| **Agents** | N/A | `~/.config/opencode/agents` (`config/opencode/agents/`) | N/A | `~/.copilot/agents` (`config/copilot/agents/*.agent.md`) |

> **Syncing Updates**: After editing files under `config/agents/`, run `mise run sync:agents` (or `make sync-agents`) to
> mirror changes into `~/.agents/` (and refresh `~/.pi/agent/AGENTS.md` when `~/.pi/agent` exists). Syncing runs with
> `--delete` and overwrites or removes unmanaged entries under `~/.agents/`.

## Capability-Tier Agents

Agents are consolidated into five capability tiers (`config/opencode/agents/` and `config/copilot/agents/`):

- **`sdlc-readonly`**: Read-only workspace tier (`edit: deny`) for Stage 0 discovery, Stage 1 refinement, and Stage 4
  verification.
- **`sdlc-worker`**: Execution tier (`edit: allow`, `gh pr merge: deny`) for Stage 2/3 development and Stage 5 PR
  workflows.
- **`pr-analyzer`**: Read-only workspace tier with gated `obsidian` CLI access for conceptual PR analysis
  (`/pr-analyze`).
- **`obsidian-curator`**: Vault curation tier with `obsidian` CLI read/link-audit access (`allow`) and confirmed
  trash-safe deletion/move access (`ask`, `permanent`/`eval`/`dev:*` denied) for `/daily-note-triage`.
- **`yolo`**: Standalone `mode: primary` agent (`user-invocable: true`, `disable-model-invocation: true` in Copilot)
  with unrestricted tool access and explicit SDLC gate bypass.

`/pr-analyze` accesses the vault through the `obsidian` CLI (requiring Obsidian to be running, with no filesystem
fallback) and asks for confirmation before writing `ENRICH` or `CREATE` updates. Both OpenCode (`obsidian *` shell
permissions) and Copilot require user confirmation before mutating vault notes.
