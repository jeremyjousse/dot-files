---
name: obsidian-vault-curation
description: Use when triaging Obsidian daily notes, classifying knowledge in a PARA vault, creating or merging Area notes, applying flat OKF metadata, checking link integrity, or separating general and Decathlon context.
---

# Obsidian Vault Curation

Use this skill to turn selected chronological notes into durable, linked knowledge while following the vault's filing,
link-integrity, and source-note rules.

## Procedure

1. **Read Vault Rules & Scope**: Read the vault root `AGENTS.md` (via
   `obsidian [vault="$OBSIDIAN_VAULT"] read path="AGENTS.md"` or the active workspace `AGENTS.md`). Identify the exact
   daily note or bounded set of notes supplied by the user. If none are specified, use the current note when it is in
   `dailyNotes/`; otherwise ask which dated notes to process rather than processing the entire folder. Process selected
   notes from newest to oldest, using their dates.
2. **Process Section by Section**: Read each source note in full. Process all of its level-two `##` thematic sections
   independently before moving to the next older note; never treat an entire daily note as one unit. Separate durable
   facts, definitions, decisions, reusable patterns, and contextual details from transient reminders, speculation, and
   meeting chatter.
3. **Search Canonical Concepts**: Search `2 Areas/` (and `2 Areas 📚/` when present) for the canonical concept and
   inspect nearby notes and relevant `index.md` files. Reuse an existing note where it fits; do not create a second note
   just because the new source uses different wording.
4. **Choose Destination by Ownership**:
   - General architecture, tools, and engineering patterns: `2 Areas/.../Code 🧑‍💻/` (matching the vault's Area tree).
   - Decathlon teams, products, systems, processes, and local applications: `2 Areas/.../Decathlon 👟/`.
   - General management, leadership, and professional practices: `2 Areas/.../Professionel 🏢/`.
   - If general knowledge also carries meaningful Decathlon context, maintain both a reusable general note and a
     separate Decathlon-specific note. Cross-link them and preserve the local detail in the Decathlon copy.
   - For other subjects, use the existing matching `2 Areas` branch or leave the material in its current PARA location
     when it is not Area knowledge.
5. **Propose Triage Plan**: Before editing, present a compact triage table with the source section, retained knowledge,
   destination, and planned action: create, merge/update, or leave in the daily note. Resolve uncertain destinations or
   potentially destructive merges with the user first; do not edit those items until confirmed.
6. **Curate Directly & Self-Containedly**: Create or update only clearly justified Area notes. For a merge, retain
   distinct information and cross-link related concepts; do not silently discard existing content. Write resulting
   content directly and self-containedly without source-attribution wording ("Selon les notes de la réunion", "D'après
   les notes", "Les notes indiquent"); preserve uncertainty in the claim itself. Do not add provenance citations,
   `Source:` lines, `sources` properties, or links to `dailyNotes/` in Area notes or curation logs. Keep useful links
   that are part of the knowledge itself, such as documentation, tools, or related Area notes. Do not turn temporary
   reminders or speculation into concepts, invent facts, or bulk-normalize existing notes.
7. **Delete Processed Notes & Verify Link Integrity via Obsidian CLI**:
   - Run the Obsidian CLI readiness preflight before any CLI command (never auto-launch Obsidian):

     ```bash
     pgrep -x Obsidian
     which obsidian
     obsidian vault="$OBSIDIAN_VAULT" vault
     ```

     (Omit `vault="$OBSIDIAN_VAULT"` when `$OBSIDIAN_VAULT` is unset or empty.)

   - Once all sections of a daily note have been imported, delete that source note individually via
     `obsidian [vault="$OBSIDIAN_VAULT"] delete path="..."` (moves to `.trash/`, never pass `permanent`); do not delete
     a note with sections still unprocessed or unresolved.

   - When cleaning up obsolete (`status: deprecated`) or reorganized notes, verify incoming links with
     `obsidian [vault="$OBSIDIAN_VAULT"] backlinks path="..."` and check vault-wide link integrity with
     `obsidian [vault="$OBSIDIAN_VAULT"] unresolved verbose format=json` before/after deletion. Prefer
     `obsidian move` / `obsidian rename` so `[[wikilinks]]` are updated natively.

   - If the shell tool or Obsidian CLI is unavailable in the active harness, report the exact `obsidian` CLI commands
     for the user to run instead of silently skipping.
8. **Metadata & Timestamps**: For new concept notes, follow the flat frontmatter convention in vault `AGENTS.md`. Use
   `type: concept`, set `status: draft` if facts need checking, and do not invent dates or certainty.
9. **Report**: Finish with a short report of the processed dates, Area files created/updated, daily or deprecated notes
   deleted, and items left for human judgment. Do not add links to daily notes in the report.

## Quality Checks

- Every claim in a durable note stays faithful to the reviewed material, with uncertainty preserved; useful knowledge
  links may be retained without presenting them as provenance citations.
- Each daily note is handled section by section, and is deleted only after all of its sections have been imported.
- The destination reflects the knowledge's owner, not merely a keyword in the text.
- A Decathlon-specific application is not lost inside a generic technical or professional note.
- Frontmatter uses no nested objects, and links use valid existing vault paths verified via `obsidian` CLI where
  available.
