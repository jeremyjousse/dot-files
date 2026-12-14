---
applyTo: "**"
---

# Universal Software Development Life Cycle (SDLC) Framework

This framework defines the mandatory 5-stage SDLC workflow (Stages 1–5) across repositories, preceded by an optional
Stage 0 discovery step. Unless explicitly exempted below, all AI agents, subagents, skills, and automated workflows MUST
strictly follow Stages 1–5 in sequential order during development tasks; no shortcuts or skipped mandatory stages are
permitted, and discovery (Stage 0) and refinement (Stage 1) must never automatically cascade into development.

> **Standalone Bypass Exemption (`yolo`)**: When the user explicitly selects the standalone `yolo` agent
> (`yolo.agent.md` or `yolo.md`), that agent is completely exempt from Stages 0–5 and all SDLC issue, branch, review,
> and commit gates. The `yolo` agent's own instructions take full precedence over this document.

---

## Stage 0: Guided Problem & Approach Discovery (Optional)

When starting from a raw idea or an ambiguous problem that needs interactive thinking before locking scope:

1. **Ground Context (`issue-discovery` skill)**:
   - Inspect an existing issue (`rtk gh issue view <id> --comments`) or accept a raw idea/problem seed.
   - Read `AGENTS.md`, relevant codebase touchpoints, caller blast radius, git history, and external docs via read-only
     tools, and traverse the 6-step reuse ladder (`minimalist-engineering.instructions.md`).
2. **Explore Trade-Offs Interactively**:
   - Summarize grounded constraints, compare 2–3 concrete options (leading with `(Recommended)`), and ask `<= 3`
     focused questions per turn until the user selects an approach.
3. **Synthesize & Confirm Draft**:
   - Propose a plain imperative English title and 3-section body (`## context` `<= 2` lines, `## Tasks & scope`,
     `## Out of Scope`) and wait for explicit user approval.
4. **Persist Draft & Hand Off to Stage 1**:
   - Check labels via `rtk gh label list`, then create (`gh issue create`) or update (`gh issue edit`) the draft via
     stdin heredoc (`--body-file - <<'EOF'`) with `Status: Refinement :page_facing_up:` when defined.
   - NEVER stamp `Status: To do :computer:`, create branches, or edit files; hand off to Stage 1 refinement
     (`review-user-story`).

---

## Stage 1: User Story & Issue Refinement Gate

Before writing ANY code, creating branches, or modifying files:

1. **Inspect Issue via GitHub CLI**:
   - `rtk gh issue view <issue-id>`
2. **Verify Refinement Gate Criteria**:
   - **Language**: All GitHub Issues, Pull Requests, commit messages, and code comments MUST be written in English.
   - **Title Quality**: Written in plain imperative English (e.g., `Add ...`, `Fix ...`, `Refine ...`, `Update ...`),
     typo-free, sentence-cased without trailing punctuation, and accurately correlated with `## Tasks & scope`.
   - **Status Label**: The issue MUST have `Status: To do :computer:` (or `Status: To do 💻`). If
     `Status: Refinement :page_facing_up:` is present or `Status: To do` is missing, refinement is required.
   - **Mandatory Sections**:
     - `## context`: Max 2 lines explaining the "why".
     - `## Tasks & scope`: Clear, split tasks and explicit boundaries.
     - `## Out of Scope`: Explicitly excluded features/actions.
3. **Refinement Action**:
   - If criteria are missing or title requires corrections: load the `review-user-story` skill, ask <= 3 clarifying
     questions, propose refined title (plain imperative English) and English body, and update the issue via
     `gh issue edit`.
4. **Task Decoupling**:
   - A request to review or scope an issue is **STRICTLY confined to Stage 1**.
   - NEVER create a branch or write code during a refinement task.

---

## Stage 2: Strict Branch Isolation

Development must NEVER occur directly on `main` or an unrelated branch.

1. **Branch Naming**:
   - `feat/<issue-id>-<short-description>`
   - `fix/<issue-id>-<short-description>`
   - `chore/<issue-id>-<short-description>`
   - `refactor/<issue-id>-<short-description>`

2. **Branch Creation Gate**:
   - NEVER create or checkout a branch automatically.
   - Propose the branch name and **wait for explicit user confirmation** before running `git checkout -b <branch>` or
     creating a worktree.

3. **Isolation Strategy**:
   - **Default (Standard Branch Isolation)**: `git checkout -b <branch>`. Keeps the workspace root aligned with the
     active session, preserves existing dependency caches (`node_modules/`, virtualenvs), and avoids cleanup overhead.
   - **Opt-in (Worktree Isolation)**: `git worktree add .worktrees/<branch> -b <branch>`. Intended for concurrent
     sessions or complete filesystem isolation. Follows the standard directory convention `.worktrees/<branch>`.

4. **Issue Status Transition**:

   - Immediately upon creating the branch and starting development, update the issue label on GitHub:

     ```bash
     gh issue edit <issue-id> --remove-label "Status: To do :computer:" --remove-label "Status: To do 💻" --add-label "Status: In progress :construction:"
     ```

---

## Stage 3: Architectural Integrity & Implementation

All implementations must conform strictly to the project's architecture contract (`sdlc-develop` skill):

1. **Scope Boundaries**:
   - Strictly implement items from `## Tasks & scope`.
   - Strictly honor `## Out of Scope`; avoid scope creep or unrequested refactoring.
2. **Project Architecture Conformance (AGENTS.md)**:
   - Consult `AGENTS.md` in the project root for layer decoupling rules, bounded contexts, domain purity, and framework
     isolation.
3. **Project Synchronization Gate**:
   - If specified in `AGENTS.md` (e.g., XcodeGen via `rtk mise run generate`, database migration generators, code
     generation), regenerate project configurations whenever files are added, moved, or deleted.
4. **Minimalist Engineering Discipline (6-Step Reuse Ladder)**:
   - Follow `minimalist-engineering.instructions.md` before writing code: (1) Does it need to exist? (2) Already in
     codebase? (3) Standard library / native platform feature? (4) Already installed dependency? (5) Readable 1-liner?
     (6) Minimum working code.
   - Maintain caller-aware changes: inspect direct callers, callees, and adjacent consumers before altering contracts.
   - Never compromise trust-boundary validation, data loss error handling, security, or accessibility.
   - Document deliberate limits using structured comments: `// shortcut: <limit>, <upgrade trigger>` (flag `no-trigger`
     as rot).
5. **Testing Discipline & Code Quality**:
   - Write targeted tests for non-trivial/risky logic (branches, loops, edge-case parsers, state machines, security,
     transactions).
   - Avoid tests for trivial glue code.
   - Format modified code using standard tasks (`rtk mise run format` or repository formatter).
6. **Living Documentation Synchronization (`AGENTS.md` & `README.md`)**:
   - Whenever changes alter repository architecture, module boundaries, directory layout, `mise` tasks, CLI
     commands/flags, configuration keys, or public interfaces, update root `AGENTS.md`, root `README.md`, and any
     affected module `README.md` in the same change.
   - Pure internal bugfixes, private refactors, or test-only changes whose contracts, architecture, and documentation
     surfaces are unchanged are exempt.
7. **Implementation Disclosure & Terse Output**:
   - Conclude implementation replies with a 1–2 line summary of what was intentionally deferred and residual risk.
   - Adopt terse communication: answer first (`[thing] [action] [reason]`), drop conversational filler, preserve
     payloads and negations verbatim, and revert to full prose for security, irreversible actions, or clarifications.
8. **No Direct Commits**:
   - Do NOT commit directly during development. Hand off to Stage 4 verification (`code-review`).

---

## Stage 4: Local Code Review & Pre-Commit Verification Gate

Before any commit is proposed (`code-review` skill):

1. **Target & Scope Resolution**:
   - By default, inspect all uncommitted working tree changes (`rtk git diff HEAD`).
   - When targeting a path or ref, inspect the specified directory, file, or git ref/range
     (`rtk git diff HEAD -- <path>` or `rtk git diff <ref>`).
2. **Run Quality Verification Suite (Fail-Fast & Warning-Aware)**:
   - **Standardized Task Runner Interface**: Prioritize raw `mise run verify` **without `rtk`** to execute all
     verification checks in one step (or individual raw tasks `mise run lint`, `mise run format:check`,
     `mise run check`) so `rtk` condensation or truncation never masks diagnostics (keep `rtk` for git, search, and
     GitHub inspection).
   - **Fallback**: If no `mise` tasks are configured, run all quality commands specified in `AGENTS.md` under
     `## Quality Commands` directly without `rtk`.
   - **Full Stream & Exit-0 Warning Inspection**: Inspect full stdout and stderr for warning-level diagnostics even on
     exit code `0`. Require zero unhandled diff-scoped warnings (`[Must fix]` / `[Should fix]`), and surface unrelated
     pre-existing baseline warnings visibly in a non-blocking `Tooling Warnings (Pre-existing)` block.
   - All checks must pass with zero errors and zero unhandled diff-scoped warnings. If checks fail, stop early.
3. **Caller-Aware Code Review**:
   - Inspect changes using the `code-review` skill and `minimalist-engineering.instructions.md` standards.
   - Trace callers, callees, and contract blast radius using `rtk rg`.
   - Evaluate against the 6-step reuse ladder, safety floor, risky-path test coverage, and `shortcut:` convention
     upgrade triggers.
   - Verify **Living Documentation Sync**: flag drift in root `AGENTS.md`, root `README.md`, or affected module
     `README.md` files when architecture, structure, `mise` tasks, CLI interfaces, or configuration keys change without
     corresponding doc updates (exempt pure internal changes with unchanged contracts).
   - Classify findings into three strict tiers: `[Must fix]`, `[Should fix]`, and `[Nice to have]`.
   - Output summary metrics (`Files Inspected`, `Diff Volume`, `Lean Potential`) and verdict (`Ready to Ship` |
     `Revisions Required` | `Blocked`).
4. **Decision Gate & Pre-Commit Approval Rule (MANDATORY)**:
   - If `Must fix` or `Should fix` findings exist, verdict is `Revisions Required` and commit proposal is blocked.
   - **Bypass Exception**: The developer may explicitly bypass blocking findings by providing a stated technical
     rationale, which must be documented in the review summary.
   - If verdict is `Ready to Ship` (or explicitly bypassed) and uncommitted changes exist:
     - Present `git status` with the list of changed files.
     - State the expected semver impact (`none` | `patch` | `minor` | `major`) and propose a ready-to-run
       `git commit -F - <<'EOF'` Conventional Commit message containing `<type>(<scope>): <precise summary>`, a detailed
       multi-line body (what changed, why, caller/config impact), and—whenever a major version migration is needed—both
       `!` in the header and a `BREAKING CHANGE:` footer (`@semantic-release/commit-analyzer` compatibility).
     - **Wait for explicit user approval** before running `git commit`.
     - **Authorship and Attribution (ALL HARNESSES)**: Do NOT add `Co-authored-by` or any other
       authorship/attribution trailer naming an AI assistant, model, or harness unless the user explicitly
       requests it. This applies across all harnesses and commit workflows, including amend/rebase
       operations; never add such trailers by default.

---

## Stage 5: Pull Request & Merge Gate

1. **Push Branch & Create Pull Request (`sdlc-pr` skill)**:
   - Gather pre-PR context before creating the PR: inspect base branch, `rtk git log <base>..HEAD`,
     `rtk git diff <base>...HEAD --stat`, `rtk gh issue view <issue-id>`, and verification/breaking-change context.
   - Push branch: `git push -u origin HEAD`.
   - Create PR via `--body-file - <<'EOF'` referencing the issue (`Closes #<id>`) with non-empty structured plain
     prose/bullet sections (`## Context`, `## What Was Built`, `## Breaking Changes & Semver Impact`, `## Verification`,
     `## Files Changed`, `## Related Issue / US`), listing only covered items and omitting uncovered ones—NEVER include
     Markdown checkboxes (`- [ ]` / `- [x]`) or PR template checklists.
   - Verify post-create via `rtk gh pr view --json url,body` (repairing with `gh pr edit --body-file -` if empty) and
     return the PR URL.
   - Inspect CI status: `rtk gh pr checks` and `rtk gh pr status` (or `rtk gh repo view` for repo inspection).
2. **PR Review Feedback Loop (`review-pr` skill)**:
   - Fetch review threads via GraphQL.
   - **Triage Assessment & User Confirmation**: Explain triage classification (Legitimate vs Non-Applicable),
     rationale, and proposed actions to the user; await explicit human confirmation before modifying code or taking
     action.
   - **Execute Legitimate**: Fix code/test, run verify, commit with approval, push, react 👍, reply via stdin heredoc,
     resolve thread.
   - **Execute Non-Applicable**: No code change, react 👎, reply with technical rationale via stdin heredoc, resolve
     thread.
3. **Merge Gate**:
   - **NEVER** run `gh pr merge`.
   - Merging is strictly reserved for human manual action once all checks and threads are resolved.
4. **Worktree Cleanup (Opt-in Workflow)**:
   - If worktree isolation was used, remove the worktree directory once the branch is merged:

     ```bash
     git worktree remove .worktrees/<branch>
     git worktree prune
     ```
