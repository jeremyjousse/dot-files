---
type: project-minutes
meeting_type: tracking-sync # tracking-sync ("How") | steering-committee ("What")
project: "<Project Name>"
stage: 2-frame # 1-study | 2-frame | 3-build-test | 4-deploy | 5-close
date: "YYYY-MM-DD"
sent_date: "YYYY-MM-DD" # Target: D+1
health: green # green | amber | red
participants:
  - "<pm-name>"
  - "<participant-name>"
tags:
  - project
  - minutes
---

# `<Tracking Sync | Steering Committee>` Minutes — `<Project Name>` (`YYYY-MM-DD`)

Parent project: `[[README]]` *(or `[[<Project Name>]]`)* | Action Plan: `[[Action Plan WBS]]` | Meetings:
`[[Meetings]]` | Decisions: `[[Progress Decisions]]`

> [!note] Governance Scope
> Use **Tracking Sync** for factual *Done / Not Done* follow-up and operational decisions on **How** to deliver
> (within validated objectives). Use **Steering Committee** for health reporting, escalations, stage-gate
> **Go / No-Go**, and decisions altering **What** (Quality/Scope, Time, or Cost). Distribute minutes by **D+1**.

---

## 1. Executive Health Snapshot

| Dimension | Status (`Green / Amber / Red`) | Trend | Factual Summary |
| --- | --- | --- | --- |
| **Overall** | `Green` | `Stable` | `<1-line headline>` |
| **Scope / Quality** | `Green` | `Stable` | `<factual note>` |
| **Schedule** | `Green` | `Stable` | `<critical path & next gate date>` |
| **Budget / Capacity** | `Green` | `Stable` | `<actual vs. planned>` |

---

## 2. Tracking — Factual Review (Past: Done / Not Done)

Review every commitment due since the last meeting purely on facts before discussing forward steering.

| ID | Commitment / Action | Owner | Due Date | Fact (`Done / Not Done`) | Variance / Blocker Note |
| --- | --- | --- | --- | --- | --- |
| `A01` | `<action>` | `<owner>` | `YYYY-MM-DD` | `Done` | `—` |
| `A02` | `<action>` | `<owner>` | `YYYY-MM-DD` | `Not Done` | `<root cause & impact>` |

---

## 3. Steering — Forward Decisions & Arbitrations

### Operational Decisions ("How" — Tracking Sync Authority)

| ID | Topic | Decision Taken | Owner | Effective Date |
| --- | --- | --- | --- | --- |
| `D-OP1` | `<operational adjustment>` | `<decision>` | `<owner>` | `YYYY-MM-DD` |

### Strategic Escalations & Arbitrations ("What" — Steering Committee Authority)

Prepare concrete options and recommendations ahead of the Steering Committee meeting.

| ID | Issue / Alert | Options Considered | PM Recommendation | Committee Decision (`Approved / Rejected / Deferred`) |
| --- | --- | --- | --- | --- |
| `D-ST1` | `<scope, budget, schedule, or gate question>` | `Opt A: ... / Opt B: ...` | `<recommended option>` | `<final decision + conditions>` |

---

## 4. Risks & Alerts Raised

| ID | Risk / Alert | Severity | Mitigation / Escalation | Owner |
| --- | --- | --- | --- | --- |
| `R1` | `<risk or alert>` | `High` | `<action>` | `<owner>` |

---

## 5. Updated Action Plan (Next Cycle)

Sync all new or revised actions back into `[[Action Plan WBS]]` and the Project Pivot Note.

| ID | Action | Intent (`Action / Decision / Info`) | Owner | Due Date |
| --- | --- | --- | --- | --- |
| `N01` | `<concrete next action>` | `For Action` | `<owner>` | `YYYY-MM-DD` |
| `N02` | `<concrete next action>` | `For Decision` | `<owner>` | `YYYY-MM-DD` |

---

## 6. Next Ritual

- **Next Meeting**: `<Tracking Sync | Steering Committee>` on `YYYY-MM-DD`
- **Cadence Adjustment Needed?** `<No | Yes — tighten cadence per drift-control rule>`
