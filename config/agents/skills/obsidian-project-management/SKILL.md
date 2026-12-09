---
name: obsidian-project-management
description: Use when initializing, framing, planning, tracking, steering, reviewing, or closing projects in an Obsidian vault using a 5-stage lifecycle, 3 continuous fundamentals, vault-language-aware Markdown deliverables, and filename hygiene checks.
---

# Obsidian Project Management Skill

Manage professional or complex projects in an Obsidian vault with a structured, company-agnostic 5-stage methodology, 3
continuous management fundamentals, lightweight Markdown deliverables adapted to the vault's configured language, and
filename hygiene checks. Works both standalone and when delegated by a vault or wiki orchestrator.

---

## Obsidian CLI Readiness Preflight (Mandatory First Step)

All vault reads, writes, searches, property updates, and file renames/moves MUST go through the `obsidian` CLI using
vault-relative paths. Never read, search, create, edit, or move vault files directly on the filesystem, never
auto-launch Obsidian, and never fall back to filesystem paths (`$OBSIDIAN_VAULT_PATH`, `~/Mon Drive/Obsidian`, or
`~/Google Drive/Mon Drive/Obsidian`).

Before running ANY `obsidian` CLI command, run these three standalone checks in order:

```bash
pgrep -x Obsidian
which obsidian
obsidian vault="$OBSIDIAN_VAULT" vault
```

- If `$OBSIDIAN_VAULT` is unset or empty (default `"Obsidian"` via `lib/lib.sh`), omit `vault=...` and run
  `obsidian vault` to target the active vault. Always place `vault="$OBSIDIAN_VAULT"` **before** the subcommand when
  targeting a specific vault.
- Alert the user immediately and stop if `pgrep -x Obsidian` or `which obsidian` exits non-zero, or if
  `obsidian ... vault` returns empty output or contains `Vault not found`, `unable to find Obsidian`, or `Error:`
  anywhere in stdout/stderr (the CLI can return exit code `0` on errors).

---

## Core Rules

- **Public, Company-Agnostic Methodology**: Keep all methodology, templates, and generated content strictly
  company-agnostic. Never include company-specific names, internal acronyms, or proprietary tool references.
- **Vault Language & Rules Resolution**: Before creating, updating, or auditing any project note or filename, list and
  read vault rules via CLI (`obsidian [vault="$OBSIDIAN_VAULT"] files folder="rules"` and
  `obsidian [vault="$OBSIDIAN_VAULT"] read path="rules/README.md"`, plus complementary rule files under `rules/` or an
  explicitly provided rules path) for language, naming, and folder conventions. Resolve the target output language in
  strict priority order:
  1. **Vault rules files** (`rules/README.md` and complementary files under `rules/` — authoritative source of truth for
     vault language and conventions).
  2. **Explicit user or caller instruction** (language explicitly requested in the prompt or delegation payload).
  3. **Fail-Safe Confirmation Gate (No Silent Fallback)**: If `rules/` or `rules/README.md` is missing (`Error: File ...
     not found`) or unreadable, or if neither vault rules nor an explicit user/caller instruction specifies the
     language, **do NOT silently fall back to English**. Emit an explicit warning explaining what is missing or
     inaccessible and ask the user to confirm the target language (and whether to continue) before creating, updating,
     or auditing notes.
  Localize all generated note prose, headings, table labels, and Title Case deliverable filenames into the resolved
  vault language without translating existing source terms away from that language. Keep YAML frontmatter keys and
  canonical enum values (`type`, `status`, `stage`, `profile`, `substage`, `health`, `planning_mode`,
  `priority_triangle`) in English for cross-vault queryability unless `rules/` explicitly defines custom frontmatter
  keys.
- **Sequential Non-Overlapping Stages**: Progress chronologically through Stages `1` to `5`. Never start the next stage
  without confirming the current stage's exit gate (**Go / No-Go**).
- **Obsidian-Native Structure**: Use YAML frontmatter, `[[wikilinks]]`, concise Markdown tables, callouts, and optional
  Mermaid Gantt diagrams so notes stay scannable for both humans and LLMs.
- **Scale Depth to Complexity**: Every stage produces its deliverables, scaled from a compact 1-page note (small
  project) to dedicated linked files (complex multi-team initiative).
- **Project Mode vs. Method**: Separate *Project Mode* (temporary cross-functional team united by shared goals rather
  than reporting lines) from *Project Management Method* (the 5 stages, gates, deliverables, and tools—applicable in any
  team structure).

---

## 5-Stage Project Lifecycle

Read `references/lifecycle-stages.md` for full checklists, activities, gate criteria, and optional IT sub-phases.

| Stage | Name | Primary Objective | Exit Gate / Milestone | Core Deliverables |
| --- | --- | --- | --- | --- |
| `1` | **Study** | Clarify the problem, purpose, SMART objectives, Cost/Time/Quality priority, opportunity, and feasibility | Scoping validated & PM appointed (**Go / No-Go**) | Project Brief, Opportunity & Feasibility summary, PM Mandate |
| `2` | **Frame** | Structure scope, governance, roles, macro-plan, budget, communication plan, and risk posture | Scope, KPIs, team, budget & macro-plan approved (**Kick-Off**) | Project Plan, Org & Missions, WBS / Macro-Plan, Risk Register, Functional Spec |
| `3` | **Build & Test** | Design, build/prototype, test, and verify the solution against KPIs *(IT profile: `3a Design`, `3b Development`, `3c UAT`)* | Tested solution meets acceptance criteria (**Go / No-Go**) | Functional & Technical Specs, Prototype/Solution, Test & UAT Results, Training Plan |
| `4` | **Deploy / Touch Down** | Roll out the solution, train users, drive adoption, and prepare operational handover | Operational readiness & value confirmed (**Touch Down**) | Rollout Plan, Deployment Reporting, Training/Comms Assets, Handover Checklist |
| `5` | **Close / Retrospective** | Measure actuals vs. SMART targets, capture lessons learned, complete handover, and release the team | Definitive closure signed off (**Close**) | Closure & Retrospective Report, Handover Sign-Off, Team Debrief |

---

## 3 Continuous Fundamentals

Practice all three across every stage. Read `references/governance-and-fundamentals.md` for detailed playbooks, role
matrices, committee templates, and cadence formulas.

1. **Communicate**: Share purpose, not micro-details. Tag every message as `For Action`, `For Information`, or
   `For Decision`. Apply `1 topic / 1 message / 1 audience`, include numbers, and simplify messaging as audience size
   grows over time. Communicate early when issues arise—silence is still communication.
2. **Plan**: Co-construct plans with the team (stages, tasks, effort, owners, start/end dates, dependencies, milestones,
   and **critical path**). Choose **retro-planning** for fixed deadlines or **forward planning** for exploratory work.
   Keep a 1-page macro-plan updated at least monthly.
3. **Track & Steer**:
   - **Track** (*past, factual*): Check **Done / Not Done** against commitments across the whole team.
   - **Steer** (*future, decisions*): Re-align plan, budget, or scope based on factual tracking.
   - **Governance Split**: The **Project Tracking Sync** (PM + team/workstream leads) decides the **How** (operational
     adjustments within objectives). The **Steering Committee** (PM + Sponsor + line managers + finance) decides the
     **What** (changes to Cost, Time, Quality, scope, or stage-gate **Go / No-Go**). Issue minutes by **D+1**.
   - **Drift Control**: Double tracking cadence to halve maximum variance between planned and actual execution.

---

## Vault Folder Layout & Templates

Store each project in its own folder using standard **Title Case with spaces** in the vault's resolved language
(never kebab-case), anchored by a single **Project Pivot Note** (`README.md` or `<Project Name>.md`) that links all
on-demand deliverables via `[[wikilinks]]`.

### Folder Routing (Standard vs. Professional Projects)

Resolve `<Projects Root>` and category subfolder names from `rules/README.md`, complementary rule files under `rules/`,
and existing vault folders (`obsidian [vault="$OBSIDIAN_VAULT"] folders`) preserving any vault-specific prefix such as
numbered/emoji PARA roots, or defaulting to `Projects/`:

- **Standard / Personal Project**: `<Projects Root>/<Project Name>/`
  *(or `<Projects Root>/<Personal Folder>/<Project Name>/` when defined in `rules/`)*.
- **Professional / Company Project**: When the user requests a professional/work project scoped to an organization
  (e.g., *"create a pro project `<Company Name>` `<Project Name>`"*), create it under:
  `<Projects Root>/<Professional Folder>/<Company Name>/<Project Name>/`
  - Resolve `<Professional Folder>` from `rules/`, existing vault folders, or the resolved vault language
    (`Professional` in English, `Professionnel` in French).
  - Keep both `<Company Name>` and `<Project Name>` in standard Title Case with spaces.
  - If the user asks for a professional project without specifying `<Company Name>`, check `rules/` for a default
    organization or ask one focused question before creating the folder.

Templates under `templates/` are written in generic English as canonical skeletons. When generating vault files,
localize headings, prose, table labels, and deliverable filenames into the vault's resolved language from `rules/` (see
`references/filename-hygiene.md` for canonical localized filenames). Write vault notes using
`obsidian [vault="$OBSIDIAN_VAULT"] create path="..." content="..."` (using `\n` for newlines and double-quoting paths
with spaces or emojis).

| Deliverable | Template Path | Vault Filename *(English example)* | When to Create |
| --- | --- | --- | --- |
| Project Pivot Note | `templates/project-pivot.md` | `README.md` or `<Project Name>.md` | Project creation (Stage 1) — kept current across Stages 1–5 |
| Project Brief | `templates/project-brief.md` | `Project Brief.md` | Stage 1 (Study) — finalized at Stage 2 Kick-Off |
| Action Plan & WBS | `templates/action-plan-wbs.md` | `Action Plan WBS.md` | Stage 2 (Frame) — updated continuously through Stage 4 |
| Progress & Decisions | `templates/progress-decisions.md` | `Progress Decisions.md` | On demand — unified features/deliverables status, Decision Log & progress changelog |
| Communications Log | `templates/communications.md` | `Communications.md` | On demand — key contacts, priorities & 1-line exchange summaries |
| Meetings Log | `templates/meetings.md` | `Meetings.md` | On demand — consolidated meetings index + short inline ad-hoc/workshop notes |
| Tracking & Steering Minutes | `templates/tracking-steering-minutes.md` | `YYYY-MM-DD Tracking Sync.md` or `YYYY-MM-DD Steering Committee.md` | Formal Project Sync or Steering Committee (send D+1, link from `Meetings.md`) |
| Closure & Retrospective | `templates/closure-retrospective.md` | `Closure Retrospective.md` | Stage 5 (Close) — presented at closure sign-off |

Create deliverables on demand rather than pre-populating empty files. Keep the Pivot Note as the live source of truth
for current `stage`, `status`, SMART objectives, ranked Cost/Time/Quality triangle, stakeholders, milestones, risks,
and next actions.

---

## Workflows

### 1. Initialize a Project (Stage 1: Study)

1. Complete the **Obsidian CLI Readiness Preflight**, read `rules/README.md` and complementary rule files under `rules/`
   via CLI (if `rules/` is inaccessible or neither `rules/` nor the caller specifies a language, emit a warning and ask
   the user to confirm before continuing), then inspect existing vault roots via
   `obsidian [vault="$OBSIDIAN_VAULT"] folders` to resolve the target language, naming rules, `<Projects Root>`, and
   vault-relative target path (routing professional projects to
   `<Projects Root>/<Professional Folder>/<Company Name>/<Project Name>/`); run the **Filename Hygiene Check** if
   attaching to an existing vault folder.
2. Gather or confirm core intake fields (ask focused questions only for missing essentials):
   - Project name (Title Case with spaces in the resolved vault language), category (`personal` or `professional` +
     `<Company Name>`), and profile (`standard` or `it`).
   - Problem statement, purpose ("the why"), and Sponsor / Project Manager.
   - Draft **SMART objectives** and explicit **Cost / Time / Quality** ranking (`1` fixed -> `3` flexible).
   - Target deadline or planning mode (`retro-planning` vs. `forward`).
3. Create the **Project Pivot Note** (`README.md` or `<Project Name>.md`) via
   `obsidian [vault="$OBSIDIAN_VAULT"] create path="<target-folder>/README.md" content="..."` from
   `templates/project-pivot.md`, localized to the resolved vault language (`stage: 1-study`, `status: active`).
4. For non-trivial initiatives, create the localized **Project Brief** (e.g., `Project Brief.md` in English or
   `Note de Cadrage.md` in French) via `obsidian [vault="$OBSIDIAN_VAULT"] create` from `templates/project-brief.md` and
   link it from the Pivot Note via `[[wikilink]]`.

### 2. Advance Stage & Gate Review

1. Read the Pivot Note and linked deliverables via `obsidian [vault="$OBSIDIAN_VAULT"] read` and check them against the
   current stage checklist in `references/lifecycle-stages.md`.
2. Verify all mandatory gate deliverables exist (`obsidian [vault="$OBSIDIAN_VAULT"] files folder="<target-folder>"`)
   and flag any missing evidence, unmitigated high risks, or unresolved dependencies.
3. Require explicit **Go / No-Go** confirmation before incrementing `stage` (`1-study` -> `2-frame` -> `3-build-test`
   -> `4-deploy` -> `5-close`; for IT profile, track `substage`: `3a-design`, `3b-development`, `3c-uat`).
4. Update the Pivot Note frontmatter via `obsidian [vault="$OBSIDIAN_VAULT"] property:set` (`stage`, `updated`), plus
   the Milestones table and Decision Log via `obsidian [vault="$OBSIDIAN_VAULT"] append` or `create overwrite` in the
   vault's resolved language.

### 3. Plan, Track & Steer

1. **Planning**: Build or refresh the localized Action Plan & WBS (`Action Plan WBS.md` or localized equivalent) via
   `obsidian [vault="$OBSIDIAN_VAULT"] create` from `templates/action-plan-wbs.md` with workstreams, owners, effort,
   dependencies, critical-path flags, and a 1-page Mermaid Gantt macro-plan.
2. **Pre-Meeting Prep**:
   - *Tracking Sync*: Read `Action Plan WBS.md` and `Progress Decisions.md` via
     `obsidian [vault="$OBSIDIAN_VAULT"] read` to gather factual **Done / Not Done** status and feature/deliverable
     updates.
   - *Steering Committee*: Summarize project health (Scope/Quality, Schedule, Budget), highlight escalations, and
     prepare explicit **decision options with recommendations** beforehand.
3. **Post-Meeting Minutes & Logs (D+1)**:
   - For formal Tracking Syncs or Steering Committees, generate localized dated minutes (`YYYY-MM-DD Tracking Sync.md` /
     `YYYY-MM-DD Steering Committee.md` or localized equivalents) via `obsidian [vault="$OBSIDIAN_VAULT"] create` from
     `templates/tracking-steering-minutes.md` and register them in `Meetings.md` (Option A hybrid index) via
     `obsidian [vault="$OBSIDIAN_VAULT"] append`.
   - For ad-hoc syncs or workshops, add a short inline entry directly in `Meetings.md` (`templates/meetings.md`) via
     `obsidian [vault="$OBSIDIAN_VAULT"] append`.
   - Record important stakeholder exchanges (1-line summary + priority) in `Communications.md`
     (`templates/communications.md`), and sync feature status, decisions (`How` / `What`), and checkpoints into
     `Progress Decisions.md` (`templates/progress-decisions.md`), the Pivot Note, and `Action Plan WBS.md` via CLI.

### 4. Close & Retrospective (Stage 5)

1. Compare final delivery against initial SMART objectives, Cost/Time/Quality targets, and baseline milestones.
2. Generate the localized Closure & Retrospective Report (`Closure Retrospective.md` or localized equivalent) via
   `obsidian [vault="$OBSIDIAN_VAULT"] create` from `templates/closure-retrospective.md` covering performance
   evaluation, lessons learned (Keep / Improve / Stop / Reusable Assets), operational handover sign-off, and team
   disengagement.
3. Update the Pivot Note frontmatter via `obsidian [vault="$OBSIDIAN_VAULT"] property:set` (`stage: 5-close`,
   `status: completed` or `cancelled`), and link the closure report via `[[wikilink]]`.

---

## Filename Hygiene Check (Language & Style Consistency)

Before creating, updating, or auditing project files in an Obsidian vault, complete the readiness preflight, resolve the
target language and naming conventions from `rules/README.md` and complementary rule files under `rules/` via CLI (or an
explicit user/caller language instruction; warn and ask user confirmation if `rules/` is inaccessible or language is
unspecified), then list files/folders in the target project folder via
`obsidian [vault="$OBSIDIAN_VAULT"] files folder="..."` and `obsidian [vault="$OBSIDIAN_VAULT"] folders folder="..."`.

1. **Detect**: Flag any project folder or `.md` filename that violates the vault's resolved conventions (read
   `references/filename-hygiene.md` for detection patterns and canonical mappings):
   - Mixed-language filenames that do not match the vault's resolved target language (e.g., French filenames in an
     English vault, or English filenames in a French vault).
   - Kebab-case (`project-brief.md`, `note-de-cadrage.md`) or snake_case (`action_plan.md`) filenames.
   - Cryptic or undated abbreviations (`CR 12 mars.md`, `Copil #3.md`).
2. **Report Before Renaming**: Present a concise `Current Path -> Proposed Path` table plus every Obsidian
   `[[wikilink]]` or Markdown link referencing the old filename across the vault
   (`obsidian [vault="$OBSIDIAN_VAULT"] backlinks` and `obsidian [vault="$OBSIDIAN_VAULT"] search:context`).
3. **Confirm & Migrate Safely**: Never silently rename existing vault files. After user confirmation:
   - Rename or move files to standard **Title Case with spaces** in the resolved vault language using
     `obsidian [vault="$OBSIDIAN_VAULT"] rename path="..." name="..."` or
     `obsidian [vault="$OBSIDIAN_VAULT"] move path="..." to="..."` (so Obsidian natively updates inbound `[[wikilinks]]`
     and embeds across the vault), preserving `README.md` or `<Project Name>.md` as the Pivot Note.
   - Optionally add the former filename (without `.md`) under YAML frontmatter `aliases:` via
     `obsidian [vault="$OBSIDIAN_VAULT"] property:set` if temporary backward compatibility is desired.
   - Confirm zero stale references or broken links remain via
     `obsidian [vault="$OBSIDIAN_VAULT"] search query="<Old Name>"` and
     `obsidian [vault="$OBSIDIAN_VAULT"] unresolved verbose`.

---

## Delegation Contract (Standalone & Orchestrator Use)

When invoked by another skill or vault orchestrator (e.g., a knowledge-base or wiki manager):

- **Inputs Expected**: Vault-relative target project folder path (or `vault` name + `category` / `organization` /
  `project_name`), requested operation (`init`, `advance-stage`, `plan`, `prepare-minutes`, `close`, or
  `audit-hygiene`), optional `rules_path` (default `rules/README.md` plus complementary files under `rules/`) or
  `language` override, and any source context (notes, meeting transcripts, goals).
- **Outputs Produced**: Updated Project Pivot Note, requested deliverable file(s) created via `obsidian` CLI using
  `templates/` localized to the resolved vault language, filename hygiene findings (if any), and a concise status
  summary (`stage`, `health`, `blockers`, `next actions`) for the caller to index.
- **Boundary**: This skill owns project methodology, stage gating, deliverable content, and filename hygiene inside
  the project folder; vault-wide index synchronization remains the caller's responsibility.
