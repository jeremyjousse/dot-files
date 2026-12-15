---
name: code-review
description: Inspect git diff with caller-aware analysis, run quality verification, output tiered findings, and prepare commit approval.
---

# Code Review & Verification Skill

This skill performs Stage 4 pre-commit verification and caller-aware code review on working tree diffs, paths, commits,
or branches.

---

## 1. Target & Diff Resolution

Resolve the diff from the provided target (or default to the working tree):

- **Path (Directory or File)**: `rtk git diff HEAD -- "<target>"`
- **Git Ref or Range** (e.g. `main...HEAD`, `HEAD~1`, `<sha>`): `rtk git diff <target>`
- **Default (No Target)**:
  - Inspect all uncommitted staged and unstaged changes: `rtk git diff HEAD`
  - If the working tree is completely clean, inspect the latest commit: `rtk git show HEAD`

---

## 2. Automated Quality Checks (Fail-Fast & Warning-Aware)

Run the project verification suite using **raw commands without `rtk`** before reviewing code so RTK condensation or
truncation never hides diagnostics (keep `rtk` for git, search, and GitHub inspection). Stop early if compilation,
linting, formatting, or tests fail:

1. **Standardized Task Runner**: Prioritize `mise` tasks directly:

   ```bash
   mise run verify
   ```

   Or isolate failures with `mise run lint`, `mise run format:check`, and `mise run check`.

2. **Fallback to `AGENTS.md`**: If no `mise` verification task exists, run all quality commands defined under
   `## Quality Commands` in `AGENTS.md` directly without `rtk`.

3. **Full Stream Inspection (Exit-0 Warnings)**:
   - Inspect **full stdout and stderr** for warning-level diagnostics even when commands exit `0` across all supported
     ecosystems:
     - **Rust**: `cargo::*` manifest lints, `cargo:warning=`, `rustc`, and `clippy` warnings
     - **JS / TS / Svelte**: `oxlint`, `eslint`, `svelte-check` (`Warning:`), `tsc`, and `vite` warnings
     - **Apple / Swift**: `xcodebuild` / `swiftc` (`warning:` lines, script/target warnings)
     - **Python**: `ruff`, `mypy` / `pyright`, and `pytest` warnings
     - **Go & Shell**: `go vet` / `go test` / compiler warnings, `shellcheck`, `shfmt`, and `oxfmt`

4. **Warning Diff Cross-Reference**:
   - Cross-reference every emitted warning against the diff (aligned with the `deslop-please` rule below):
     - **Diff-Scoped Warnings**: Warnings introduced in or affecting touched files, manifests (`Cargo.toml`,
       `package.json`, `pyproject.toml`, `project.yml`), or downstream targets impacted by the diff MUST be classified
       as `[Must fix]` (broken manifest/contract, safety/lint denial risk) or `[Should fix]` (introduced compiler, lint,
       type, unused-item, or a11y warnings).
     - **Pre-Existing Baseline Warnings**: Unrelated baseline warnings already on `main` are non-blocking (unless
       `verify` exits non-zero), but MUST NEVER be silently dropped—surface all of them in the dedicated
       `Tooling Warnings (Pre-existing)` block.

---

## 3. Caller-Aware Code Review

0. **Stack-Specific Review Skills**:
   - Inspect touched file types in the diff and load matching stack review skills per `language-skills.instructions.md`:
     - `*.rs` / `Cargo.toml` -> `rust-senior-review` (with `rust-best-practices`)
     - `*.svelte` / `*.ts` / `*.js` / `*.css` / `tauri.conf.json` -> `frontend-senior-review` (with
       `frontend-best-practices`)
     - `*.py` / `pyproject.toml` / `uv.lock` -> `python-best-practices`
     - Technical `*.md` docs (`README.md`, ADRs, changelogs, guides) -> `documentation-best-practices`
   - Apply their Pass 1 anti-slop, correctness, security, and accessibility checks within this review's tiered findings
     (`Must fix`, `Should fix`, `Nice to have`); surface any high-value un-adopted Pass 2 pattern under `Nice to have`
     (or `Should fix` when preventing concrete defects) while preserving the output schema in Section 4.
1. **Blast Radius Analysis**:
   - Never review diffs in isolation.
   - Trace callers and callers of callers using `rtk rg` or language symbols.
   - Inspect callees, imported modules, and adjacent interfaces for contract breaks, type mismatches, or missing
     edge-case handling.
2. **Minimalist Quality Standard**:
   - Evaluate against the 6-step reuse ladder: Can new code be eliminated, composed with standard library features, or
     replaced with a 1-liner?
   - Verify safety floor: Ensure trust-boundary validation, error handling, security, and accessibility are not
     weakened.
   - Verify test relevance: Ensure non-trivial risky logic (branches, loops, parsers, state machines, transactions) is
     covered by targeted tests while honoring any `AGENTS.md` testing exemptions.
   - Check `shortcut:` conventions: Verify any deliberate compromises have concrete upgrade triggers.
3. **Structural Slop Check (`deslop-please`)**:
   - When the target repository contains supported languages (`rust`, `typescript`/`ts`/`js`, `go`, `python`/`py`),
     `deslop-please` is installed, and `AGENTS.md` does not exempt architectural layering checks, run `deslop-please`
     (append `--allow .deslop-please.allow` when `.deslop-please.allow` exists; pass `--lang <lang>` when scoping to one
     language).
   - Do NOT fail the Stage 4 gate solely because `deslop-please` exits non-zero on unrelated pre-existing legacy
     findings.
   - Cross-reference reported `module-cycle`, `tangle`, `field-leak`, and `shallow-module` findings against the diff:
     classify structural issues introduced or worsened in touched modules as `[Should fix]` (or `[Must fix]` if they
     break module boundaries or introduce cycles), proposing first-principles deep-module/narrow-interface fixes rather
     than mechanical moves.
4. **Living Documentation Sync (`AGENTS.md` & `README.md`)**:
   - Check whether the diff alters architecture boundaries, directory layout, `mise` tasks, CLI commands/flags,
     configuration keys, or public APIs/behavior.
   - If corresponding updates to root `AGENTS.md`, root `README.md`, or affected module `README.md` files are missing,
     flag the drift as `[Should fix]` (or `[Must fix]` if `AGENTS.md` defines doc synchronization as a blocking gate).
     Exempt pure internal bugfixes, private refactors, and test-only changes with unchanged contracts.

---

## 4. Output Format

Organize all review findings into three strict tiers:

### 1. Must Fix (Bugs, security risks, data loss, broken contracts)

If none found, explicitly state "None".

### 2. Should Fix (Caller breakage, performance cliffs, missing risky-path tests, unhandled errors, diff-scoped tool warnings)

If none found, explicitly state "None".

### 3. Nice to Have (Simplification, dead code removal, readability)

If none found, explicitly state "None".

### Finding Structure

Every finding MUST follow this exact schema:

```markdown
### [<Tier>] <Finding Title> (`<file>:<line>`)

- **What this is**: Concise description of the changed or introduced behavior.
- **Problem**: Technical explanation of why this fails, degrades, or introduces risk.
- **Fix**: Concrete code or architecture change to resolve the issue.
- **If we skip it**: Exact operational failure, regression, or maintenance cost if left unfixed.
- **Lean**: `-N lines possible` (or `N/A - line neutral`).
```

### Tooling Warnings (Pre-existing)

Non-blocking baseline warnings unrelated to the diff. State "None" when zero warnings were emitted; group by
tool/category with counts if > 20 items so none are silently dropped.

### Review Summary

End the review with a concise metrics block:

```markdown
### Summary
- **Target**: <Scope or ref inspected>
- **Files Inspected**: <count>
- **Diff Volume**: +<additions> / -<deletions>
- **Lean Potential**: -<lines> total possible line reduction
- **Verdict**: <Ready to Ship | Revisions Required | Blocked>
```

---

## 5. Decision Gate & Pre-Commit Protocol

1. **Evaluate Verdict**:
   - If `Must fix` or `Should fix` findings exist, verdict is `Revisions Required` (or `Blocked`). Do NOT propose a
     commit.
   - **Bypass Exception**: If the developer explicitly requests a bypass with a stated technical rationale, record it in
     the summary (`Ready to Ship (Bypassed: <rationale>)`) and proceed.
   - If only `Nice to have` findings exist (or clean), verdict is `Ready to Ship`.
2. **Pre-Commit Gate**:
   - Run `rtk git status` to inspect changed files.
   - If the working tree is clean (ad-hoc review of a commit/ref), conclude here.
   - If uncommitted changes exist and verdict is `Ready to Ship` (or bypassed):
     1. List modified, untracked, and deleted files.

     2. State the expected semver impact (`none` | `patch` | `minor` | `major`) under
        `@semantic-release/commit-analyzer` rules (`fix`/`perf` -> `patch`, `feat` -> `minor`, `!` + `BREAKING CHANGE:`
        -> `major`, other types without breaking changes -> `none`).

     3. Propose a ready-to-run Conventional Commit command via `git commit -F - <<'EOF'` (without any AI
        `Co-authored-by` or attribution trailer unless explicitly requested) containing:
        - **Header**: `<type>(<scope>): <precise summary>` (use `<type>(<scope>)!: <precise summary>` when a major
          version migration is needed).
        - **Body**: A blank line followed by a detailed multi-line explanation covering **what changed**, **why**, and
          **caller/config impact**.
        - **Breaking Change Footer** (when `major` semver impact applies): Include **both** `!` in the header AND a
          `BREAKING CHANGE: <migration details>` footer for `@semantic-release/commit-analyzer` compatibility.

        ```bash
        git commit -F - <<'EOF'
        <type>(<scope>): <precise summary>

        What changed:
        - <concise description of changes>

        Why:
        - <motivation / issue context>

        Impact:
        - <caller, configuration, or operational impact>
        EOF
        ```

        *(For breaking changes, append `\n\nBREAKING CHANGE: <migration steps and affected contracts>` and append `!`
        before `:` in the header.)*

     4. **STOP AND WAIT** for explicit user approval before running `git commit`.
