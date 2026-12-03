---
name: sdlc-pr
description: Execute SDLC Stage 5 pull request creation by checking branch state, pushing, opening a PR referencing the issue, and inspecting CI.
---

# SDLC Pull Request Creation Skill (Stage 5)

Use this skill to push a completed development branch, create a Pull Request linked to the target issue, and verify CI
checks.

---

## Guardrails

- **No Direct Merge**: NEVER run `gh pr merge`. Merging is strictly reserved for human action once checks pass.
- **No Uncommitted Changes**: Ensure the working tree is clean before pushing or opening a PR.
- **No PR Checkboxes**: NEVER include Markdown checkboxes (`- [ ]` / `- [x]`) in PR descriptions, even if
  `.github/PULL_REQUEST_TEMPLATE.md` (or `.github/PULL_REQUEST_TEMPLATE/`) exists in the target repository; use plain
  prose or bullet points instead, listing only covered items and omitting uncovered ones.
- **No Empty PR Bodies**: Always gather repository, commit, diff, issue, and verification context beforehand and verify
  post-create that the PR body is populated.

---

## Execution Protocol

1. **Pre-Flight Check & Context Gathering**:
   - Determine the issue ID from the argument or active branch name (e.g. `feat/<id>-...`, `fix/<id>-...`,
     `chore/<id>-...`).

   - Verify active branch is NOT `main` (or the repository's default branch):

     ```bash
     git branch --show-current
     ```

     If on `main`, stop immediately and warn the user.

   - Verify working tree is clean (`rtk git status`). If uncommitted changes exist, hand off to Stage 4 verification
     (`code-review`) first.

   - Determine the base branch (e.g. `main` or `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`) and
     inspect branch history, diff summary, issue scope, and verification/breaking-change context before drafting the PR:

     ```bash
     rtk gh repo view
     rtk git log <base>..HEAD
     rtk git diff <base>...HEAD --stat
     rtk gh issue view <issue-id>
     ```

   - Inspect commits on `<base>..HEAD` for `!` headers or `BREAKING CHANGE:` footers, `feat`/`fix` types, and note all
     verification commands executed in Stage 4 (`mise run verify`, tests, checks) so the PR body accurately reflects
     semver impact and verification.

2. **Push Branch to Remote**:

   ```bash
   git push -u origin HEAD
   ```

3. **Create Pull Request**:
   - NEVER include Markdown checkboxes (`- [ ]` / `- [x]`) in PR bodies, even if `.github/PULL_REQUEST_TEMPLATE.md` (or
     `.github/PULL_REQUEST_TEMPLATE/`) exists in the target repository. List only covered items and omit uncovered
     ones—do not leave placeholder lines or empty sections.

   - Pass the structured body via `--body-file - <<'EOF'`:

     ```bash
     gh pr create --title "<type>(<scope>): <summary>" --body-file - <<'EOF'
     ## Context
     <Why this change exists, grounded in the issue and commits>

     ## What Was Built
     - <Concrete change or implementation detail>

     ## Breaking Changes & Semver Impact
     <Expected semver bump (none | patch | minor | major) and migration notes, or "None (no breaking changes)">

     ## Verification
     - <Only checks/commands actually executed and their outcome>

     ## Files Changed
     - `<path>`: <concise summary of change>

     ## Related Issue / US
     Closes #<issue-id>
     EOF
     ```

4. **Post-Create Body Check, CI Inspection & Report**:
   - Validate immediately after creation that the PR URL exists and the body is non-empty:

     ```bash
     rtk gh pr view --json url,body
     ```

     If `body` is empty or incomplete, populate it immediately with `gh pr edit --body-file - <<'EOF'` using the
     structured sections above.

   - Output the PR URL.

   - Inspect PR status and CI checks:

     ```bash
     rtk gh pr status
     rtk gh pr checks
     ```

   - Remind the user that review feedback can be handled with Stage 5 review (`review-pr` skill) and merging remains
     strictly human-controlled.
