---
type: action-plan-wbs
project: "<Project Name>"
stage: 2-frame # 2-frame | 3-build-test | 4-deploy
planning_mode: forward # forward | retro-planning
last_reviewed: "YYYY-MM-DD"
review_cadence: bi-weekly # weekly | bi-weekly | monthly
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
tags:
  - project
  - action-plan
  - wbs
---

# Action Plan & WBS — `<Project Name>`

Parent project: `[[README]]` *(or `[[<Project Name>]]`)*

> [!tip] Planning Discipline
> Co-construct this plan with the team, flag **Critical Path (`CP`)** tasks, and refresh it at least monthly (or every
> Tracking Sync during high-tempo stages).

---

## 1. One-Page Macro-Plan (Mermaid Gantt)

```mermaid
gantt
  title <Project Name> — Macro-Plan
  dateFormat YYYY-MM-DD
  axisFormat %Y-%m

  section 1. Study
  Scoping & Feasibility          :s1, 2026-01-05, 14d
  Gate 1 — Go/No-Go              :milestone, m1, after s1, 0d

  section 2. Frame
  Project Plan & Functional Spec :s2, after m1, 21d
  Gate 2 — Kick-Off              :milestone, m2, after s2, 0d

  section 3. Build & Test
  Build & Test Solution          :s3, after m2, 45d
  Gate 3 — Solution Validated    :milestone, m3, after s3, 0d

  section 4. Deploy
  Training & Rollout             :s4, after m3, 21d
  Gate 4 — Touch Down            :milestone, m4, after s4, 0d

  section 5. Close
  Retrospective & Handover       :s5, after m4, 10d
  Gate 5 — Closure               :milestone, m5, after s5, 0d
```

---

## 2. Work Breakdown Structure (WBS) & Action Plan

Mark tasks on the zero-float **Critical Path** with `Yes` under `CP`. Update `Status` factually (`Done`,
`In Progress`, `Blocked`, `Not Started`) before each Tracking Sync.

| ID | Stage | Workstream / Deliverable | Task | Owner | Effort | Start | End | Depends On | CP | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `T01` | `1. Study` | Scoping | Finalize Project Brief & SMART KPIs | `<pm>` | `2d` | `YYYY-MM-DD` | `YYYY-MM-DD` | `—` | `Yes` | `Done` |
| `T02` | `2. Frame` | Governance | Confirm team missions & line-manager capacity | `<pm>` | `3d` | `YYYY-MM-DD` | `YYYY-MM-DD` | `T01` | `Yes` | `In Progress` |
| `T03` | `2. Frame` | Requirements | Complete Functional Specification | `<lead>` | `5d` | `YYYY-MM-DD` | `YYYY-MM-DD` | `T01` | `Yes` | `Not Started` |
| `T04` | `3. Build` | Solution | Build & integrate core increment | `<owner>` | `15d` | `YYYY-MM-DD` | `YYYY-MM-DD` | `T03` | `Yes` | `Not Started` |
| `T05` | `3. Build` | Testing / UAT | Execute acceptance tests & fix defects | `<owner>` | `8d` | `YYYY-MM-DD` | `YYYY-MM-DD` | `T04` | `Yes` | `Not Started` |
| `T06` | `4. Deploy` | Rollout | Train end users & deploy solution | `<owner>` | `5d` | `YYYY-MM-DD` | `YYYY-MM-DD` | `T05` | `Yes` | `Not Started` |
| `T07` | `5. Close` | Handover | Run retrospective & sign operational handover | `<pm>` | `3d` | `YYYY-MM-DD` | `YYYY-MM-DD` | `T06` | `Yes` | `Not Started` |

---

## 3. Critical Path & Schedule Optimization Log

- **Current Critical Path**: `T01 -> T02/T03 -> T04 -> T05 -> T06 -> T07`
- **Schedule Variance**: `<0 days | +X days behind baseline>`
- **Optimization Levers Applied** *(Add divisible resources / Anticipate / Parallelize / De-scope with risk check)*:
  - `YYYY-MM-DD`: `<lever applied, impact on critical path, residual risk>`

---

## 4. Key External Dependencies

| Dependency | External Owner / Team | Needed By | Status | Fallback / Escalation |
| --- | --- | --- | --- | --- |
| `<dependency>` | `<team-or-vendor>` | `YYYY-MM-DD` | `On Track / At Risk` | `<mitigation>` |
