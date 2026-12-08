# Filename Hygiene & Language Consistency Reference

Standardize Obsidian project folders and deliverable filenames to clean, human-readable **Title Case with spaces** in
the vault's resolved target language (never kebab-case or snake_case, while preserving `README.md` for Pivot Notes) so
note titles and `[[wikilinks]]` render naturally across Obsidian, scripts, and AI agents.

---

## Target Language Resolution

Always determine the vault's target language **before** flagging or renaming files:

1. **Vault Rules Files**: Read `<vault-root>/rules/README.md` and complementary rule files under `<vault-root>/rules/`
   (or a caller-supplied rules path). Treat any explicit language, filename, or folder convention defined there as
   authoritative.
2. **Prompt / Caller Override**: Use the language explicitly requested by the user or delegating skill when `rules/`
   does not define one.
3. **Fail-Safe Confirmation Gate (No Silent Fallback)**: If `<vault-root>/rules/` is missing or unreadable, or if
   neither vault rules nor an explicit user/caller instruction specifies the language,
   **do NOT silently fall back to English**. Emit an explicit warning and ask the user to confirm the target language
   before flagging, creating, or renaming files.

---

## Naming Standard

- **Project Folder**: Standard Title Case with spaces in the resolved vault language (e.g., English
  `Customer Portal Migration/`, French `Migration Portail Client/`). Preserve existing vault prefix conventions if the
  vault uses numbered/emoji top-level areas, while keeping the project folder name itself in Title Case.
- **Professional / Organization-Scoped Path**: Route professional projects under
  `<Projects Root>/<Professional Folder>/<Company Name>/<Project Name>/` (where `<Professional Folder>` matches
  `<vault-root>/rules/` or the resolved vault language: `Professional` in English, `Professionnel` in French), keeping
  both `<Company Name>` and `<Project Name>` in Title Case with spaces.
- **Project Pivot Note**: `README.md` or `<Project Name>.md` (e.g., `Customer Portal Migration.md` or
  `Migration Portail Client.md`).
- **Deliverable Files**: Standard Title Case with spaces (`.md`) in the resolved vault language; prefix dated meeting
  records with `YYYY-MM-DD` followed by a space (e.g., `2026-03-10 Steering Committee.md` or
  `2026-03-10 Comité de Pilotage.md`). Never use kebab-case (`project-brief.md`) or snake_case (`action_plan.md`) in
  the vault.
- **Accents & Characters**: Standard language diacritics (`é`, `è`, `ê`, `ô`, `ç`, etc.) are valid when they match the
  vault's resolved language unless `<vault-root>/rules/` specifies ASCII-only filenames. Always avoid filesystem-unsafe
  characters (`/ \ : * ? " < > |`).

---

## Detection Rules

Flag a folder or file during a **Filename Hygiene Check** when any of the following conditions match:

1. **Language Mismatch**: Filenames written in a different language than the vault's resolved target language (for
   example, French names like `Note de cadrage.md`, `Plan d'actions.md`, `CR Copil.md`, `Bilan cloture.md` in an
   English vault — or English names like `Project Brief.md`, `Action Plan WBS.md`, `Closure Retrospective.md` in a
   French vault).
2. **Kebab-Case, Snake-Case, or Cryptic Abbreviations**: Hyphenated/underscored names (e.g., `project-brief.md`,
   `note-de-cadrage.md`, `action-plan-wbs.md`, `closure_report.md`, `customer-portal-migration/`) or undated/cryptic
   meeting files like `CR 12 mars.md`, `Copil #3.md`, or `Suivi projet.md`.
3. **Filesystem-Unsafe or Inconsistent Punctuation**: Filenames containing colons, slashes, hashtags, or inconsistent
   date formats (`12-03-2026`, `20260310`) instead of `YYYY-MM-DD`.

---

## Canonical Filename Mapping Table

Use the column matching the vault's resolved language (from `<vault-root>/rules/` or user confirmation). Adapt similarly
for any other language specified in `<vault-root>/rules/`.

| Role / Deliverable | Canonical English *(Reference)* | Example French *(when `rules/` = French)* | Common Non-Standard Patterns to Flag |
| --- | --- | --- | --- |
| Project Pivot Note | `README.md` or `<Project Name>.md` | `README.md` or `<Nom du Projet>.md` | `projet.md`, `fiche-projet.md`, `synthese-projet.md` |
| Project Brief / Scoping Note | `Project Brief.md` | `Note de Cadrage.md` | `note-de-cadrage.md`, `project-brief.md`, `etude-projet.md` |
| Project Manager Mandate | `PM Mission.md` | `Lettre de Mission.md` | `lettre-de-mission.md`, `mission-cdp.md`, `pm-mission.md` |
| Functional Specification | `Functional Spec.md` | `Cahier des Charges Fonctionnel.md` | `cahier-des-charges.md`, `cdc-fonctionnel.md`, `functional-spec.md` |
| Technical Specification | `Technical Spec.md` | `Spécifications Techniques.md` | `specs-techniques.md`, `cdc-technique.md`, `technical-spec.md` |
| Action Plan, WBS & Macro-Plan | `Action Plan WBS.md` | `Plan d'Actions WBS.md` | `plan-d-actions.md`, `action-plan-wbs.md`, `macro-planning.md` |
| Progress, Features & Decisions | `Progress Decisions.md` | `Avancement et Décisions.md` | `avancement.md`, `decisions.md`, `progress-decisions.md` |
| Communications & Stakeholders Log | `Communications.md` | `Échanges.md` | `echanges.md`, `emails.md`, `communications.md` |
| Consolidated Meetings Log | `Meetings.md` | `Réunions.md` | `reunions.md`, `meetings.md`, `comptes-rendus.md` |
| Risk Register | `Risk Register.md` | `Registre des Risques.md` | `analyse-risques.md`, `registre-risques.md`, `risk-register.md` |
| Communication Plan | `Communication Plan.md` | `Plan de Communication.md` | `plan-communication.md`, `plan-com.md`, `communication-plan.md` |
| Tracking Sync Minutes ("How") | `YYYY-MM-DD Tracking Sync.md` | `YYYY-MM-DD Comité de Suivi.md` | `cr-suivi-*.md`, `CR suivi *.md`, `YYYY-MM-DD-tracking-sync.md` |
| Steering Committee Minutes ("What") | `YYYY-MM-DD Steering Committee.md` | `YYYY-MM-DD Comité de Pilotage.md` | `cr-copil-*.md`, `Copil #3.md`, `YYYY-MM-DD-steering-committee.md` |
| Test & UAT Results | `Test Results.md` | `Résultats de Recette.md` | `recette.md`, `cahier-recette.md`, `test-results.md` |
| Rollout & Handover Plan | `Deployment Plan.md` | `Plan de Déploiement.md` | `plan-deploiement.md`, `deploiement.md`, `deployment-plan.md` |
| Closure & Retrospective Report | `Closure Retrospective.md` | `Bilan et Clôture.md` | `dossier-cloture.md`, `bilan-projet.md`, `REX.md`, `closure-retrospective.md` |

---

## Safe Obsidian Migration Protocol

Never rename files silently in an active vault. Follow these five steps:

### Step 0: Resolve Vault Rules

Read `<vault-root>/rules/README.md` and complementary rule files under `<vault-root>/rules/` to confirm the target
language and naming convention before auditing. If `rules/` is inaccessible or specifies no language (and no explicit
language instruction was given), emit an explicit warning and ask the user to confirm the target language before
auditing.

### Step 1: Audit & Link Discovery

1. List all directories and `.md` files inside the target project folder (and parent folder if auditing a portfolio).
2. Flag every folder or filename violating the resolved target language or Title Case with spaces convention.
3. Search the vault for all inbound Obsidian `[[wikilinks]]`, `[[Old Name|Alias]]`, embeds `![[Old Name]]`, and
   relative Markdown links `[text](Old%20Name.md)` pointing to any flagged file.

### Step 2: Propose Migration Plan (Wait for Confirmation)

Present a compact table to the user before touching any file (example for an English vault; adapt target column to
match `<vault-root>/rules/`):

| Current Path | Proposed Path | Inbound Links to Update |
| --- | --- | --- |
| `<Project Name>/note-de-cadrage.md` | `<Project Name>/Project Brief.md` | `README.md`, `2026-03-10 Steering Committee.md` |
| `<Project Name>/cr-copil-2026-03-10.md` | `<Project Name>/2026-03-10 Steering Committee.md` | `README.md` |

### Step 3: Execute Link-Preserving Migration

After explicit user confirmation:

1. Rename each file (and folder, if approved) to its canonical Title Case path with spaces in the resolved vault
   language.
2. Update every inbound `[[wikilink]]`, embed, and Markdown link across the affected notes.
3. Optionally add the former filename (without `.md`) under YAML frontmatter `aliases:` if external bookmarks or habit
   lookups benefit from temporary searchability.
4. Keep YAML frontmatter keys (`stage`, `status`, `type`) aligned with canonical English values (unless overridden by
   `<vault-root>/rules/`) while preserving all existing project facts verbatim.

### Step 4: Post-Migration Verification

1. Confirm zero stale references to old filenames remain in the project folder and discovered inbound notes.
2. Confirm the Project Pivot Note links every active deliverable via updated `[[wikilinks]]`.
