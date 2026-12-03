---
name: github
description:
  Use when reading, managing or updating User Stories (US), GitHub issues, or creating and managing Pull Requests (PR)
  with the gh CLI.
---

# GitHub CLI (`gh`) Workflow

Use `gh` (GitHub CLI) for all interactions with the GitHub remote repository, including User Stories (tracked as GitHub
Issues) and Pull Requests. All actions must comply with the 5-stage SDLC.

## Repository Inspection

- **View repository information**:

  ```bash
  rtk gh repo view
  ```

- **Inspect repository details in JSON format (e.g. owner and name)**:

  ```bash
  gh repo view --json owner,name
  ```

## User Stories (US) / GitHub Issues

In projects adhering to this SDLC, User Stories and tasks are tracked as GitHub Issues.

### Reading a US

- **View issue details**:

  ```bash
  rtk gh issue view <issue_number>
  ```

- **View issue with full discussion**:

  ```bash
  rtk gh issue view <issue_number> --comments
  ```

- **List active User Stories**:

  ```bash
  rtk gh issue list --state open --limit 20
  ```

- **Search for specific US**:

  ```bash
  rtk gh issue list --search "<keyword>"
  ```

### Updating a US

- **Post progress, design notes, or completion updates**:

  ```bash
  gh issue comment <issue_number> --body "Comment text"
  ```

- **Edit issue labels or assignees**:

  ```bash
  gh issue edit <issue_number> --add-label "<label>"
  ```

- **Close a completed US directly**:

  ```bash
  gh issue close <issue_number> --comment "Implemented in PR #..."
  ```

### GitHub Issue Labels

- **List available labels**:

  ```bash
  rtk gh label list
  ```

Standard status and type labels:

- **Status labels**:
  - `Status: Refinement :page_facing_up:` — Issue being scoped, questions asked.
  - `Status: To do :computer:` (or `Status: To do 💻`) — Issue refined, validated, ready for development (SDLC Stage 1
    gate).
  - `Status: In progress :construction:` — Active development underway (transitioned immediately upon branch creation in
    SDLC Stage 2).
  - `Status: Done :heavy_check_mark:` — Task completed.
  - `Status: Abandoned :no_entry:` — Canceled or superseded.
- **Type labels**:
  - `Type: Feature :gift:` — New features.
  - `Type: Bug :boom:` — Bug fixes.
  - `Type: Chore :broom:` — Maintenance, tooling, dependency updates, or chore tasks.
  - `Type: Idea :bulb:` — Concepts and ideas.

### Branch Creation Rule

- NEVER create or switch to a branch automatically.

- Do not propose or create a branch during an issue review/refinement request. Branch creation belongs to Stage 2 and
  requires an explicit instruction from the user to develop the issue.

- When development is requested, always propose the branch name first (e.g., `feat/<issue-id>-<name>`,
  `fix/<issue-id>-<name>`, `chore/<issue-id>-<name>`) and **wait for the user's explicit validation** before creating it
  (`git checkout -b <branch>`).

- **Issue Status Transition**: Immediately upon creating the branch and starting development, update the issue status
  label:

  ```bash
  gh issue edit <issue_number> --remove-label "Status: To do :computer:" --remove-label "Status: To do 💻" --add-label "Status: In progress :construction:"
  ```

### Commit Validation Rule (NEVER commit directly)

- DO NOT commit directly or automatically after code modifications or tests.
- Present `rtk git status` and the list of modified/added/deleted files so the user has time to inspect them.
- State the expected semver impact (`none` | `patch` | `minor` | `major`) and propose a ready-to-run
  `git commit -F - <<'EOF'` Conventional Commit block (without any AI `Co-authored-by` trailer unless explicitly
  requested):
  - **Header**: `<type>(<scope>): <precise summary>` (use `<type>(<scope>)!: <precise summary>` when a major version
    migration is required).
  - **Body**: A blank line followed by a multi-line explanation of what changed, why, and caller/config impact.
  - **Breaking Change Footer**: Whenever a major version migration is needed, include both `!` in the header AND a
    `BREAKING CHANGE: <migration details>` footer (`@semantic-release/commit-analyzer` compatibility).
- **Wait for the user's explicit approval of the files and proposed commit message** before executing `git commit`.

---

## Pull Requests (PR)

### Pre-PR Checklist

1. Inspect repository/base branch, branch commits, diff summary, and issue context:

   ```bash
   rtk git status
   rtk git log <base>..HEAD
   rtk git diff <base>...HEAD --stat
   rtk gh issue view <issue_number>
   ```

2. Verify quality and tests (run `rtk mise run verify` or commands in `AGENTS.md`) and check commits for breaking
   changes or semver impact.

3. Push current branch to remote (only after explicit user confirmation):

   ```bash
   git push -u origin HEAD
   ```

### Creating a Pull Request

- Create the PR with a Conventional Commit title, issue reference, and structured plain prose/bullet sections via
  `--body-file - <<'EOF'`—list only covered items, omit uncovered ones, and NEVER include Markdown checkboxes (`- [ ]` /
  `- [x]`):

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
  Closes #<issue_number>
  EOF
  ```

- **Post-create validation**: Verify immediately that the PR body is non-empty (`rtk gh pr view --json url,body`); if
  empty or incomplete, repair via `gh pr edit --body-file - <<'EOF'`.

- **Title conventions**: Match Conventional Commits (`feat: ...`, `fix: ...`, `refactor: ...`).

- **Return the PR URL** to the user upon creation.

### Monitoring & Reviewing PRs

- **Check PR status & diff**:

  ```bash
  rtk gh pr status
  rtk gh pr view
  rtk gh pr diff
  ```

- **Check CI workflow status**:

  ```bash
  rtk gh pr checks
  ```

- **Triage and resolve PR review comments**: For inspecting, triaging, replying to, and resolving PR review threads,
  load the `review-pr` skill.
