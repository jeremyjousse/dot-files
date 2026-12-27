---
description: Triage Obsidian daily notes into durable Area knowledge using the obsidian-curator agent
argument-hint: '[daily-note-path-or-dates]'
agent: obsidian-curator
---

Load and follow the `obsidian-vault-curation` skill to triage the specified daily notes: $ARGUMENTS

If no daily notes were specified above, ask which dated notes in `dailyNotes/` to process rather than processing the
entire folder.

When rewriting, reviewing, summarizing, or curating notes, write the resulting content directly and self-containedly
without source-attribution wording, provenance citations, `Source:` lines, `sources` properties, or links to
`dailyNotes/`. Use the `obsidian` CLI (`obsidian delete`, `obsidian backlinks`, `obsidian unresolved`) after running the
readiness preflight.
