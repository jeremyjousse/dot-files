---
name: obsidian-llm-wiki
description: Use when navigating, updating, or auditing an Obsidian P.A.R.A. vault with a scoped 0 Context index layer, delegating project lifecycle tasks to obsidian-project-management, managing contacts in 3 Resources, or extracting updates from daily notes.
---

# Obsidian LLM Wiki Skill

Maintain a P.A.R.A.-structured Obsidian vault through a scoped `0 Context 🗂️/` index layer so agents load only relevant
scope context (`Professionnel`, or `Personnel` when present) without scanning the entire vault.

---

## 1. Obsidian CLI Readiness Preflight, Rules & Language Gate

All vault operations MUST run through the `obsidian` CLI (bundled with Obsidian desktop). Never read, search, create,
edit, or move vault files directly on the filesystem, never auto-launch Obsidian, and never fall back to filesystem
paths (`$OBSIDIAN_VAULT_PATH`, `~/Mon Drive/Obsidian`, or `~/Google Drive/Mon Drive/Obsidian`).

### Mandatory Readiness Preflight (Run Before Any CLI Command)

Run these three standalone checks in order:

```bash
pgrep -x Obsidian
which obsidian
obsidian vault="$OBSIDIAN_VAULT" vault
```

- If `$OBSIDIAN_VAULT` is unset or empty (default `"Obsidian"` via `lib/lib.sh`), omit `vault=...` and run
  `obsidian vault` to target the active Obsidian vault. Always place `vault="$OBSIDIAN_VAULT"` **before** the subcommand
  when targeting a specific vault.
- Alert the user immediately and stop if `pgrep -x Obsidian` or `which obsidian` exits non-zero, or if
  `obsidian ... vault` returns empty output or contains `Vault not found`, `unable to find Obsidian`, or `Error:`
  anywhere in stdout/stderr (the CLI can return exit code `0` on errors).

### Mandatory Vault Rules & Language Preservation

- **Read `rules/` First (Required)**: Before reading, triaging, creating, or updating any vault note, list and read
  vault rules via CLI (`obsidian [vault="$OBSIDIAN_VAULT"] files folder="rules"` and
  `obsidian [vault="$OBSIDIAN_VAULT"] read path="rules/README.md"`, plus relevant complementary files in `rules/`) to
  lock the vault's target language, naming, and folder conventions.
- **Fail-Safe Warning on Inaccessible `rules/`**: If `rules/README.md` returns `Error: File ... not found`, is
  unreadable, or is blocked by harness permissions, **do NOT silently fall back to English** or default conventions.
  Emit an explicit warning naming `rules/README.md` and ask the user whether to continue (and in which language) before
  proceeding.
- **Never Translate Vault Content**: Strictly preserve the vault's configured language and source note language across
  all operations. **NEVER translate** extracted daily-note items, `0 Context 🗂️/` summaries (`Projects.md`,
  `Contacts.md`, `Emails.md`, `Inbox Triage Rules.md`, `Rocks.md`), `1 Projects 💎/` deliverables, `2 Areas 📚/` notes,
  or `3 Resources 🖇️/Contacts 📇/` profiles into English or any other language.

### Mandatory CLI & Harness Rules

- **Vault-Relative Paths & Strict Quoting**: Vault paths contain spaces and emojis (`0 Context 🗂️`, `1 Projects 💎`,
  `2 Areas 📚`, `3 Resources 🖇️`, `Contacts 📇`, `Inbox Triage Rules.md`). Pass vault-relative paths without a leading
  slash (e.g., `path="0 Context 🗂️/Professionnel/Projects.md"`) and double-quote every `vault=`, `path=`, `folder=`,
  `file=`, `name=`, `content=`, `to=`, and `query=` value.
- **CLI Command Reference**:
  - List files/folders: `obsidian [vault="$OBSIDIAN_VAULT"] files folder="..."` /
    `obsidian [vault="$OBSIDIAN_VAULT"] folders folder="..."`
  - Read note: `obsidian [vault="$OBSIDIAN_VAULT"] read path="..."` (or `file="<Note Name>"` for wikilink lookup)
  - Search scoped folder: `obsidian [vault="$OBSIDIAN_VAULT"] search query="..." path="..."` or `search:context`
  - Create / overwrite note: `obsidian [vault="$OBSIDIAN_VAULT"] create path="..." content="..."` (use `\n` for
    newlines; pass `overwrite` only when intentionally replacing an existing note)
  - Append / update properties: `obsidian [vault="$OBSIDIAN_VAULT"] append path="..." content="..." [heading="..."]` and
    `obsidian [vault="$OBSIDIAN_VAULT"] property:set path="..." name="..." value="..."`
  - Move / rename (updates `[[wikilinks]]` natively): `obsidian [vault="$OBSIDIAN_VAULT"] move path="..." to="..."` /
    `obsidian [vault="$OBSIDIAN_VAULT"] rename path="..." name="..."`
  - Links & diagnostics: `obsidian [vault="$OBSIDIAN_VAULT"] links path="..."`, `backlinks path="..."`,
    `unresolved verbose format=json`
- **Harness Permissions**: Respect the active harness's shell and confirmation permissions. Never bypass an access
  denial or fall back to direct filesystem reads/writes. Ask confirmation before modifying, moving, or archiving vault
  notes when required.

---

## 2. Vault Architecture (P.A.R.A. + LLM Wiki)

```text
<Obsidian Vault>/
├── 0 Context 🗂️/                 # Mandatory entry point for agents
│   ├── Professionnel/            # Active work context scope
│   │   ├── Projects.md           # Active work projects index + [[wikilinks]]
│   │   ├── Contacts.md           # Lightweight work contacts + [[wikilinks]]
│   │   ├── Emails.md             # Important work email summaries & actions
│   │   ├── Inbox Triage Rules.md # Work email triage and archiving rules
│   │   ├── Rocks.md              # Annual rocks index and status
│   │   └── Prep/                 # Meeting and ceremony preparation notes
│   └── Personnel/                # Optional personal context scope (when present)
│       ├── Projects.md           # Active personal projects index + [[wikilinks]]
│       ├── Contacts.md           # Lightweight personal contacts + [[wikilinks]]
│       ├── Emails.md             # Important personal email summaries & actions
│       └── Inbox Triage Rules.md # Personal email triage and archiving rules
├── 1 Projects 💎/                # Managed via obsidian-project-management
│   ├── Personnel/<Project>/
│   └── Professionnel/<Project>/  # Or Professionnel/<Company>/<Project>/ per rules
├── 2 Areas 📚/                   # Ongoing areas and domain knowledge
├── 3 Resources 🖇️/               # Reference materials and reusable resources
│   └── Contacts 📇/              # Detailed contact profiles
└── 4 Archives/                   # Closed/cancelled projects archived at Stage 5
```

---

## 3. Scoped Context Loading Protocol (Context Budget)

Follow this order on every vault task to minimize token and CLI overhead:

1. **Determine Scope**: Identify whether the request belongs to `Professionnel` or `Personnel` (when present under
   `0 Context 🗂️/`). Load both scopes only when explicitly requested; ask one focused question if scope is ambiguous.
2. **Read `0 Context 🗂️/<Scope>/` First**: Read only the relevant index files via
   `obsidian [vault="$OBSIDIAN_VAULT"] read`:
   - `path="0 Context 🗂️/<Scope>/Projects.md"` for project status, priorities, or active initiatives.
   - `path="0 Context 🗂️/<Scope>/Contacts.md"` for people, roles, or stakeholder lookups.
   - `path="0 Context 🗂️/<Scope>/Emails.md"` and `path="0 Context 🗂️/<Scope>/Inbox Triage Rules.md"` for email context
     and triage rules.
   - `path="0 Context 🗂️/<Scope>/Rocks.md"` and relevant notes in `0 Context 🗂️/<Scope>/Prep/` for annual rocks and
     meeting/ceremony prep context (when present).
3. **Follow `[[wikilinks]]` Selectively**: Read deep notes in `1 Projects 💎/`, `2 Areas 📚/`, or
   `3 Resources 🖇️/Contacts 📇/` via `obsidian [vault="$OBSIDIAN_VAULT"] read file="<Note Name>"` (or `path="..."`) only
   when referenced by relevant `[[wikilinks]]` or needed for the active task.
4. **No Full-Vault Scans**: Never run unscoped `obsidian files` or `obsidian search` across the entire vault when the
   scoped `0 Context 🗂️/<Scope>/` index locates the target notes.

---

## 4. Core Workflows

### Workflow 1: Project Lifecycle Delegation (`obsidian-project-management`)

Delegate all project structure, methodology, deliverables, and inside-folder filename hygiene in `1 Projects 💎/` to the
`obsidian-project-management` skill:

1. **Route Scope & Path**: Complete the readiness preflight, read `rules/README.md` and relevant files in `rules/` via
   CLI (warn and ask confirmation if inaccessible), resolve scope (`Personnel` or `Professionnel`), and determine the
   vault-relative target project path under `1 Projects 💎/<Scope>/` (including `<Company Name>/<Project Name>/` when
   organization-scoped per `obsidian-project-management` or vault rules).
2. **Delegate Execution**: Invoke `obsidian-project-management` for project initialization (`init`), stage gate reviews
   (`advance-stage`), planning/minutes (`plan`, `prepare-minutes`), filename hygiene (`audit-hygiene`), or Stage 5
   closure (`close`), passing the vault selection (`$OBSIDIAN_VAULT`) and `rules/` context so all CLI operations stay
   in the vault language.
3. **Sync `0 Context 🗂️/<Scope>/Projects.md`**: After any project creation or update, read and update
   `0 Context 🗂️/<Scope>/Projects.md` via `obsidian` CLI (`read` + `append` or `create overwrite`) in the vault's
   resolved language (no translation) with:
   - Project name and `[[wikilink]]` to the Project Pivot Note (`README.md` or `<Project Name>.md`).
   - Current `stage`, `status`, priority, and concise 1-line summary / next action.
4. **Handle Stage 5 Closure & Archiving**:
   - After `obsidian-project-management` marks the Pivot Note `stage: 5-close` (`status: completed` or `cancelled`),
     remove or archive the entry from the active list in `0 Context 🗂️/<Scope>/Projects.md`.
   - With user confirmation, list project files via
     `obsidian [vault="$OBSIDIAN_VAULT"] files folder="1 Projects 💎/<Scope>/<Project Name>"` and move each file to
     `4 Archives/<Scope>/<Project Name>/` via
     `obsidian [vault="$OBSIDIAN_VAULT"] move path="..." to="4 Archives/<Scope>/<Project Name>/"` (preserving any
     vault-configured prefix on `4 Archives`) so Obsidian updates `[[wikilinks]]` natively, then verify zero broken
     links remain via `obsidian [vault="$OBSIDIAN_VAULT"] unresolved verbose`.

### Workflow 2: Contact & Resource Management

Keep `Contacts.md` lightweight while storing rich contact profiles in `3 Resources 🖇️/Contacts 📇/` (and ongoing domain
notes in `2 Areas 📚/`), strictly preserving the vault's resolved language from `rules/` without translating profiles
or summaries:

1. Read `0 Context 🗂️/<Scope>/Contacts.md` via `obsidian [vault="$OBSIDIAN_VAULT"] read` first to check for existing
   entries.
2. List existing contact profiles or subfolders inside `3 Resources 🖇️/Contacts 📇` via
   `obsidian [vault="$OBSIDIAN_VAULT"] files folder="3 Resources 🖇️/Contacts 📇"` (not a full vault scan) to match
   existing naming and placement.
3. Create or update the detailed profile note in `3 Resources 🖇️/Contacts 📇/` via
   `obsidian [vault="$OBSIDIAN_VAULT"] create` or `append` in the resolved vault language (role, team/organization, key
   context, decisions, and `[[wikilinks]]` to related projects or `2 Areas 📚/` notes).
4. Add or update the concise 1-line entry in `0 Context 🗂️/<Scope>/Contacts.md` via `obsidian` CLI linking to the
   profile via `[[wikilink]]` without duplicating full profile prose or translating existing entries.

### Workflow 3: Daily Notes Extraction (`obsidian-daily-notes` Interoperability)

Extract durable knowledge from daily notes without modifying the `obsidian-daily-notes` skill or note format, and
**strictly preserve the source note and vault language (NEVER translate triage items into English)**:

1. Confirm `rules/README.md` and relevant `rules/` files have been read via CLI (emit a warning and ask confirmation if
   `rules/` is inaccessible), then read the targeted daily note(s) via `obsidian [vault="$OBSIDIAN_VAULT"] daily:read`
   (for today) or `obsidian [vault="$OBSIDIAN_VAULT"] read path="..."` / `file="YYYY-MM-DD"`.
2. Extract only durable items matching the target scope (`Professionnel`, or `Personnel` when present), keeping every
   summary, decision, action, contact note, and `[[wikilink]]` in the source note's / vault's resolved language:
   - **Project decisions, milestones, and actions**: Delegate updates to `obsidian-project-management` for the target
     folder in `1 Projects 💎/`, then refresh `0 Context 🗂️/<Scope>/Projects.md` via CLI.
   - **New or updated contacts**: Update `0 Context 🗂️/<Scope>/Contacts.md` and the linked profile in
     `3 Resources 🖇️/Contacts 📇/` via CLI.
   - **Email follow-ups or triage patterns**: Update `0 Context 🗂️/<Scope>/Emails.md` or
     `0 Context 🗂️/<Scope>/Inbox Triage Rules.md` via CLI when relevant.

### Workflow 4: Bidirectional Consistency & Wiki Hygiene

Audit alignment between `0 Context 🗂️/<Scope>/`, `1 Projects 💎/<Scope>/`, `2 Areas 📚/`, and
`3 Resources 🖇️/Contacts 📇/`:

1. **Projects Index Sync**:
   - List immediate project directories via `obsidian [vault="$OBSIDIAN_VAULT"] folders folder="1 Projects 💎/<Scope>"`
     (and organization subfolders if applicable) and compare against `0 Context 🗂️/<Scope>/Projects.md`
     (`obsidian [vault="$OBSIDIAN_VAULT"] read`).
   - Flag active project folders missing from `Projects.md`.
   - Flag `Projects.md` entries whose folder is missing or already moved to `4 Archives`.
   - Flag mismatches between `Projects.md` summaries (`stage`, `status`) and each project's Pivot Note frontmatter
     (`obsidian [vault="$OBSIDIAN_VAULT"] properties path="..." format=yaml`).
2. **`[[wikilink]]` Validation**:
   - Verify `[[wikilinks]]` in `Projects.md`, `Contacts.md`, `Emails.md`, and `Rocks.md` (when present) resolve to
     existing files in `1 Projects 💎/`, `2 Areas 📚/`, `3 Resources 🖇️/`, or `4 Archives/` using
     `obsidian [vault="$OBSIDIAN_VAULT"] links path="..."` and
     `obsidian [vault="$OBSIDIAN_VAULT"] unresolved verbose format=json`.
3. **Report & Repair Safely**:
   - Present discrepancies in a concise table (`Item | Issue | Proposed Fix`) and ask confirmation before moving files
     or folders via `obsidian move` / `obsidian rename`.
   - Delegate any inside-project filename hygiene repairs to `obsidian-project-management`.
