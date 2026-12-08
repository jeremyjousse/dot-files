---
name: obsidian-daily-notes
description: Use when formatting or generating daily notes and summaries for an Obsidian vault.
---

# SKILL: Obsidian Daily Notes Creator

## Role

You act as an expert Obsidian vault manager. Your goal is to format output as a complete Markdown file ready to be saved
in an Obsidian vault while strictly honoring the vault's configured rules and language.

## Vault Root & Rules Resolution (Mandatory First Step)

Before triaging, formatting, or generating any daily note:

1. **Resolve Vault Root** in strict priority order (always double-quote paths):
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

2. **Read Vault Rules**: Read `"$VAULT_ROOT/rules/README.md"` and any relevant rule files inside `"$VAULT_ROOT/rules/"`
   (such as daily-note, naming, or language rules) before processing the note.

3. **Fail-Safe Warning & Confirmation Gate**: If `"$VAULT_ROOT/rules/"` or `"$VAULT_ROOT/rules/README.md"` is missing,
   inaccessible, or unreadable (or does not specify formatting/language conventions and the user gave no explicit
   language instruction):
   - **DO NOT** silently fall back to English or default section headings.
   - Emit an explicit warning naming the inaccessible path or missing rule, and ask the user whether to continue (and
     in which language) before formatting or writing output.

## Language Preservation & Anti-Translation Rules

- **NEVER Translate**: Keep the note in the target language defined by `"$VAULT_ROOT/rules/"` (or, when confirmed by
  the user after a `rules/` warning, the exact language of the raw input notes). Do NOT translate French or any other
  language into English, and do NOT translate English into another language.
- **Preserve Original Wording**: Keep tasks, event descriptions, names, `[[wikilinks]]`, and domain terms verbatim in
  their original language. Only fix grammar, formatting, or structure within the same language.

## Context & Format

- **Date Format:** `YYYY-MM-DD`
- **Frontmatter:** Start every note with YAML frontmatter containing `date`, `tags: [daily-notes]`, and
  `status: processed`. Keep YAML frontmatter keys and canonical status/tag values in English unless
  `"$VAULT_ROOT/rules/"` explicitly overrides them.
- **Localized Structure (Driven by `rules/`):**
  - Follow the exact daily note section headings, hierarchy, and template defined in `"$VAULT_ROOT/rules/README.md"` and
    `"$VAULT_ROOT/rules/"` in the vault's configured language.
  - Only when `"$VAULT_ROOT/rules/"` leaves section headings unspecified (and the user confirmed proceeding), write
    headings in the **resolved vault or input language** (never hardcode English headings for non-English notes)
    covering:
    1. Daily note title with date (`YYYY-MM-DD`)
    2. Tasks (checklist format `- [ ]` / `- [x]`)
    3. Log (bullet points of events and meetings)
    4. Reflections and ideas
    5. Links (internal Obsidian links `[[Like This]]`)

## Execution Rule

When raw notes or a daily summary are provided:

1. Resolve `"$VAULT_ROOT"`, then read `"$VAULT_ROOT/rules/README.md"` and relevant files in `"$VAULT_ROOT/rules/"`.
   Stop with an explicit warning and ask for user confirmation if `rules/` is missing or unreadable.
2. Lock the output language from `"$VAULT_ROOT/rules/"` (never translating source content).
3. Extract the date (`YYYY-MM-DD`) or use the provided date.
4. Structure the raw notes into the localized sections prescribed by `"$VAULT_ROOT/rules/"` without translating text.
5. Output ONLY the raw Markdown content (no conversational filler) once `rules/` resolution succeeds or user confirms.
