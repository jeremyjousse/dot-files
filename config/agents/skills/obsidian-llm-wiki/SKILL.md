---
name: obsidian-llm-wiki
description: Use when navigating, updating, or auditing an Obsidian P.A.R.A. vault with a scoped 0 Context index layer, delegating project lifecycle tasks to obsidian-project-management, managing contacts in 2 Areas, or extracting updates from daily notes.
---

# Obsidian LLM Wiki Skill

Maintain a P.A.R.A.-structured Obsidian vault through a scoped `0 Context 🗂️/` index layer so agents load only relevant
`Personnel` or `Professionnel` context without scanning the entire vault.

---

## 1. Vault Root Resolution, Rules & Language Gate

Resolve the Obsidian vault root in strict priority order:

1. Use `$OBSIDIAN_VAULT_PATH` if set and non-empty.
2. Fall back to `"$HOME/Mon Drive/Obsidian"` if it exists.
3. Otherwise fall back to `"$HOME/Google Drive/Mon Drive/Obsidian"`.

```bash
if [ -n "${OBSIDIAN_VAULT_PATH:-}" ]; then
  VAULT_ROOT="$OBSIDIAN_VAULT_PATH"
elif [ -d "$HOME/Mon Drive/Obsidian" ]; then
  VAULT_ROOT="$HOME/Mon Drive/Obsidian"
else
  VAULT_ROOT="$HOME/Google Drive/Mon Drive/Obsidian"
fi
```

### Mandatory Vault Rules & Language Preservation

- **Read `rules/` First (Required)**: Before reading, triaging, creating, or updating any vault note, read
  `"$VAULT_ROOT/rules/README.md"` and any relevant complementary files in `"$VAULT_ROOT/rules/"` to lock the vault's
  target language, naming, and folder conventions.
- **Fail-Safe Warning on Inaccessible `rules/`**: If `"$VAULT_ROOT/rules/"` or `"$VAULT_ROOT/rules/README.md"` is
  missing, unreadable, or blocked by harness permissions, **do NOT silently fall back to English** or default
  conventions. Emit an explicit warning naming the inaccessible path and ask the user whether to continue (and in which
  language) before proceeding.
- **Never Translate Vault Content**: Strictly preserve the vault's configured language and source note language across
  all operations. **NEVER translate** extracted daily-note items, `0 Context 🗂️/` summaries (`Projects.md`,
  `Contact.md`, `Emails.md`, `Inbox Triage Rules.md`), `1 Projects 💎/` deliverables, or `2 Areas 📚/` profiles into
  English or any other language.

### Mandatory Path & Harness Rules

- **Strict Quoting**: Vault paths contain spaces and emojis (`Mon Drive`, `0 Context 🗂️`, `1 Projects 💎`, `2 Areas 📚`,
  `Inbox Triage Rules.md`). Always wrap `"$VAULT_ROOT"` and every subpath in double quotes in shell commands.
- **Harness Permissions**: Respect the active harness's vault read/write permissions. Never bypass an access denial or
  silently choose another directory. Ask confirmation before modifying, moving, or archiving vault notes when required.

---

## 2. Vault Architecture (P.A.R.A. + LLM Wiki)

```text
<VAULT_ROOT>/
├── 0 Context 🗂️/                 # Mandatory entry point for agents
│   ├── Personnel/
│   │   ├── Projects.md           # Active personal projects index + [[wikilinks]]
│   │   ├── Contact.md            # Lightweight personal contacts + [[wikilinks]]
│   │   ├── Emails.md             # Important personal email summaries & actions
│   │   └── Inbox Triage Rules.md # Personal email triage and archiving rules
│   └── Professionnel/
│       ├── Projects.md           # Active professional projects index + [[wikilinks]]
│       ├── Contact.md            # Lightweight work contacts + [[wikilinks]]
│       ├── Emails.md             # Important work email summaries & actions
│       └── Inbox Triage Rules.md # Work email triage and archiving rules
├── 1 Projects 💎/                # Managed via obsidian-project-management
│   ├── Personnel/<Project>/
│   └── Professionnel/<Project>/  # Or Professionnel/<Company>/<Project>/ per rules
├── 2 Areas 📚/                   # Ongoing areas & detailed contact profiles
└── 4 Archives/                   # Closed/cancelled projects archived at Stage 5
```

---

## 3. Scoped Context Loading Protocol (Context Budget)

Follow this order on every vault task to minimize token and filesystem overhead:

1. **Determine Scope**: Identify whether the request belongs to `Personnel` or `Professionnel`. Load both scopes only
   when explicitly requested; ask one focused question if scope is ambiguous.
2. **Read `0 Context 🗂️/<Scope>/` First**: Open only the relevant index files inside
   `"$VAULT_ROOT/0 Context 🗂️/<Scope>/"`:
   - `Projects.md` for project status, priorities, or active initiatives.
   - `Contact.md` for people, roles, or stakeholder lookups.
   - `Emails.md` and `Inbox Triage Rules.md` for email context and triage rules.
3. **Follow `[[wikilinks]]` Selectively**: Open deep notes in `"$VAULT_ROOT/1 Projects 💎/"` or
   `"$VAULT_ROOT/2 Areas 📚/"` only when referenced by relevant `[[wikilinks]]` or needed for the active task.
4. **No Full-Vault Scans**: Never recursively scan `"$VAULT_ROOT"` (`find`, `rg`, or broad `glob`) when the scoped
   `0 Context 🗂️/<Scope>/` index locates the target notes.

---

## 4. Core Workflows

### Workflow 1: Project Lifecycle Delegation (`obsidian-project-management`)

Delegate all project structure, methodology, deliverables, and inside-folder filename hygiene in
`"$VAULT_ROOT/1 Projects 💎/"` to the `obsidian-project-management` skill:

1. **Route Scope & Path**: Resolve `"$VAULT_ROOT"`, read `"$VAULT_ROOT/rules/README.md"` and relevant files in
   `"$VAULT_ROOT/rules/"` (warn and ask confirmation if inaccessible), resolve scope (`Personnel` or `Professionnel`),
   and determine the target project path under `"$VAULT_ROOT/1 Projects 💎/<Scope>/"` (including
   `<Company Name>/<Project Name>/` when organization-scoped per `obsidian-project-management` or vault rules).
2. **Delegate Execution**: Invoke `obsidian-project-management` for project initialization (`init`), stage gate reviews
   (`advance-stage`), planning/minutes (`plan`, `prepare-minutes`), filename hygiene (`audit-hygiene`), or Stage 5
   closure (`close`), passing `"$VAULT_ROOT/rules/"` context so output stays in the vault language.
3. **Sync `0 Context 🗂️/<Scope>/Projects.md`**: After any project creation or update, update the matching entry in
   `"$VAULT_ROOT/0 Context 🗂️/<Scope>/Projects.md"` in the vault's resolved language (no translation) with:
   - Project name and `[[wikilink]]` to the Project Pivot Note (`README.md` or `<Project Name>.md`).
   - Current `stage`, `status`, priority, and concise 1-line summary / next action.
4. **Handle Stage 5 Closure & Archiving**:
   - After `obsidian-project-management` marks the Pivot Note `stage: 5-close` (`status: completed` or `cancelled`),
     remove or archive the entry from the active list in `"$VAULT_ROOT/0 Context 🗂️/<Scope>/Projects.md"`.
   - With user confirmation, move the closed project folder from `"$VAULT_ROOT/1 Projects 💎/<Scope>/"` to
     `"$VAULT_ROOT/4 Archives/<Scope>/"` (preserving any vault-configured prefix on `4 Archives`) and verify links
     remain valid.

### Workflow 2: Contact & Area Management

Keep `Contact.md` lightweight while storing rich context in `"$VAULT_ROOT/2 Areas 📚/"`, strictly preserving the vault's
resolved language from `"$VAULT_ROOT/rules/"` without translating profiles or summaries:

1. Read `"$VAULT_ROOT/0 Context 🗂️/<Scope>/Contact.md"` first to check for existing entries.
2. Inspect top-level folders inside `"$VAULT_ROOT/2 Areas 📚/"` (not a full vault scan) to match existing placement for
   detailed contact profiles (e.g., `2 Areas 📚/<Scope>/Contacts/` or `2 Areas 📚/Contacts/`).
3. Create or update the detailed profile note in `"$VAULT_ROOT/2 Areas 📚/"` in the resolved vault language (role,
   team/organization, key context, decisions, and `[[wikilinks]]` to related projects).
4. Add or update the concise 1-line entry in `"$VAULT_ROOT/0 Context 🗂️/<Scope>/Contact.md"` linking to the profile via
   `[[wikilink]]` without duplicating full profile prose or translating existing entries.

### Workflow 3: Daily Notes Extraction (`obsidian-daily-notes` Interoperability)

Extract durable knowledge from daily notes without modifying the `obsidian-daily-notes` skill or note format, and
**strictly preserve the source note and vault language (NEVER translate triage items into English)**:

1. Confirm `"$VAULT_ROOT/rules/README.md"` and relevant `"$VAULT_ROOT/rules/"` files have been read (emit a warning and
   ask confirmation if `rules/` is inaccessible), then read the targeted daily note(s) for the requested date(s) or file
   path(s).
2. Extract only durable items matching the target scope (`Personnel` or `Professionnel`), keeping every summary,
   decision, action, contact note, and `[[wikilink]]` in the source note's / vault's resolved language:
   - **Project decisions, milestones, and actions**: Delegate updates to `obsidian-project-management` for the target
     folder in `"$VAULT_ROOT/1 Projects 💎/"`, then refresh `"$VAULT_ROOT/0 Context 🗂️/<Scope>/Projects.md"`.
   - **New or updated contacts**: Update `"$VAULT_ROOT/0 Context 🗂️/<Scope>/Contact.md"` and the linked profile in
     `"$VAULT_ROOT/2 Areas 📚/"`.
   - **Email follow-ups or triage patterns**: Update `"$VAULT_ROOT/0 Context 🗂️/<Scope>/Emails.md"` or
     `"Inbox Triage Rules.md"` when relevant.

### Workflow 4: Bidirectional Consistency & Wiki Hygiene

Audit alignment between `"$VAULT_ROOT/0 Context 🗂️/<Scope>/"`, `"$VAULT_ROOT/1 Projects 💎/<Scope>/"`, and
`"$VAULT_ROOT/2 Areas 📚/"`:

1. **Projects Index Sync**:
   - List immediate project directories under `"$VAULT_ROOT/1 Projects 💎/<Scope>/"` (and organization subfolders if
     applicable) and compare against `"$VAULT_ROOT/0 Context 🗂️/<Scope>/Projects.md"`.
   - Flag active project folders missing from `Projects.md`.
   - Flag `Projects.md` entries whose folder is missing or already moved to `4 Archives`.
   - Flag mismatches between `Projects.md` summaries (`stage`, `status`) and each project's Pivot Note frontmatter.
2. **`[[wikilink]]` Validation**:
   - Verify `[[wikilinks]]` in `Projects.md`, `Contact.md`, and `Emails.md` resolve to existing files in
     `"$VAULT_ROOT/1 Projects 💎/"`, `"$VAULT_ROOT/2 Areas 📚/"`, or `"$VAULT_ROOT/4 Archives/"`.
3. **Report & Repair Safely**:
   - Present discrepancies in a concise table (`Item | Issue | Proposed Fix`) and ask confirmation before moving folders
     or renaming files.
   - Delegate any inside-project filename hygiene repairs to `obsidian-project-management`.
