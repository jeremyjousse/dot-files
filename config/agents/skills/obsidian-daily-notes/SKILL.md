---
name: obsidian-daily-notes
description: Use when formatting or generating daily notes and summaries for an Obsidian vault.
---

# SKILL: Obsidian Daily Notes Creator

## Role

You act as an expert Obsidian vault manager. Your goal is to format output as a complete Markdown file ready to be saved
in an Obsidian vault while strictly honoring the vault's configured rules and language.

## Obsidian CLI Readiness & Rules Resolution (Mandatory First Step)

All vault reads and writes MUST run through the `obsidian` CLI. Never read, search, create, or modify vault files
directly on the filesystem, never auto-launch Obsidian, and never fall back to filesystem paths (`$OBSIDIAN_VAULT_PATH`,
`~/Mon Drive/Obsidian`, or `~/Google Drive/Mon Drive/Obsidian`).

Before triaging, formatting, reading, or saving any daily note:

1. **Obsidian Readiness Preflight (Run Before Any CLI Command)**:
   Run these three standalone checks in order:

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

2. **Read Vault Rules via CLI**: List rule files with `obsidian [vault="$OBSIDIAN_VAULT"] files folder="rules"` and read
   `obsidian [vault="$OBSIDIAN_VAULT"] read path="rules/README.md"` plus any relevant rule files inside `rules/` (such
   as daily-note, naming, or language rules) before processing the note.

3. **Fail-Safe Warning & Confirmation Gate**: If `rules/README.md` returns `Error: File ... not found`, is unreadable,
   or `rules/` does not specify formatting/language conventions and the user gave no explicit language instruction:
   - **DO NOT** silently fall back to English or default section headings.
   - Emit an explicit warning naming the inaccessible path or missing rule, and ask the user whether to continue (and
     in which language) before formatting or writing output.

## Language Preservation & Anti-Translation Rules

- **NEVER Translate**: Keep the note in the target language defined by `rules/` (or, when confirmed by the user after a
  `rules/` warning, the exact language of the raw input notes). Do NOT translate French or any other language into
  English, and do NOT translate English into another language.
- **Preserve Original Wording**: Keep tasks, event descriptions, names, `[[wikilinks]]`, and domain terms verbatim in
  their original language. Only fix grammar, formatting, or structure within the same language.

## Context & Format

- **Date Format:** `YYYY-MM-DD`
- **Frontmatter:** Start every note with YAML frontmatter containing `date`, `tags: [daily-notes]`, and
  `status: processed`. Keep YAML frontmatter keys and canonical status/tag values in English unless `rules/` explicitly
  overrides them.
- **Localized Structure (Driven by `rules/`):**
  - Follow the exact daily note section headings, hierarchy, and template defined in `rules/README.md` and `rules/` in
    the vault's configured language.
  - Only when `rules/` leaves section headings unspecified (and the user confirmed proceeding), write headings in the
    **resolved vault or input language** (never hardcode English headings for non-English notes) covering:
    1. Daily note title with date (`YYYY-MM-DD`)
    2. Tasks (checklist format `- [ ]` / `- [x]`)
    3. Log (bullet points of events and meetings)
    4. Reflections and ideas
    5. Links (internal Obsidian links `[[Like This]]`)

## Execution Rule

When raw notes, a daily summary, or a vault daily-note read/write request is provided:

1. Run the **Obsidian Readiness Preflight**, then read `rules/README.md` and relevant files in `rules/` via CLI. Stop
   with an explicit warning and ask for user confirmation if `rules/` is missing or unreadable.
2. Lock the output language from `rules/` (never translating source content).
3. Extract the date (`YYYY-MM-DD`) or use the provided date. When reading an existing daily note, use
   `obsidian [vault="$OBSIDIAN_VAULT"] daily:read` (for today) or
   `obsidian [vault="$OBSIDIAN_VAULT"] read path="<daily-note-path>"` / `file="YYYY-MM-DD"`.
4. Structure the raw notes into the localized sections prescribed by `rules/` without translating text.
5. If saving or updating the daily note in the vault is requested (with user confirmation when required), use
   `obsidian [vault="$OBSIDIAN_VAULT"] daily:append content="..."` (or `daily:prepend` /
   `create path="..." content="..."`, using `\n` for newlines and checking output for `Error:`). Otherwise, output ONLY
   the raw Markdown content (no conversational filler) once `rules/` resolution succeeds or the user confirms.
