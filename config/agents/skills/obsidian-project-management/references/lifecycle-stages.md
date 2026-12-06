# 5-Stage Project Lifecycle Reference

Detailed stage-by-stage playbook for managing projects chronologically without overlapping stages. Every stage produces
concrete deliverables (scaled in depth to project size) and concludes with a formal decision gate (**Milestone / Go or
No-Go**).

---

## Core Concepts

- **Project Definition**: Designing and building concrete solutions to a defined problem within fixed **Time**,
  **Cost**, and **Quality/Performance** targets. Applicable to any domain (software/IT, product, operations, logistics,
  organizational change, HR, expansion).
- **Project Mode vs. Project Management Method**:
  - **Project Mode** is a temporary, cross-functional working organization where contributors are united by shared
    objectives rather than hierarchical reporting lines. It bridges silos, integrates diverse skills/geographies, and
    prevents casual commitments through explicit Go/No-Go gates.
  - **Project Management Method** is the structured sequence of 5 stages, gates, deliverables, and tools—usable both in
    project mode and within a standard functional hierarchy.
- **Definitions**:
  - **Deliverable**: A formal artifact produced by a stage to structure work and support decisions. All core
    deliverables should exist, with depth scaled to project complexity.
  - **Milestone (Gate)**: A formal decision validating completion of one stage and authorizing entry into the next.
  - **Tool**: A practical artifact (Action Plan, WBS, Presentation Kit, Status Dashboard) used to animate the project.
  - **Kick-Off**: Formal meeting bringing the project team and clients/stakeholders together to present validated
    objectives, roles, and expected execution (closes Stage 2 / launches Stage 3).
  - **Touch Down**: Formal meeting bringing the project team and clients/stakeholders together to present the delivered
    final result and officially announce operational delivery (closes Stage 4).

---

## Lifecycle Overview

```text
[ Pre-Project ]        [ Execution / Realization ]                [ Operations ]
 1. Study ──(Go/No-Go)──> 2. Frame ──(Kick-Off)──> 3. Build & Test ──(Go/No-Go)──> 4. Deploy ──(Touch Down)──> 5. Close
```

Stages run **chronologically and never overlap**. If a major assumption breaks during a later stage, escalate to the
Steering Committee rather than silently blurring stage boundaries.

---

## Stage 1: Study (`1-study` — Pre-Project)

### Stage 1 Objective

Understand the underlying problem, establish meaning ("the why"), clarify expected outcomes, evaluate opportunity and
feasibility, and decide whether the organization should commit.

### Stage 1 Checklist

- [ ] Capture the initial request and business problem with the **Project Sponsor**.
- [ ] Run an internal and external baseline assessment (current state, constraints, benchmarks).
- [ ] Conduct an **Opportunity Study** (value, strategic alignment, expected ROI/impact).
- [ ] Conduct a **Feasibility Study** (technical, financial, resource capacity, timeline realism).
- [ ] Draft **SMART objectives** and explicitly rank the **Cost / Time / Quality** triangle with the Sponsor.
- [ ] Formalize the **Project Brief (Scoping Note)** with the Sponsor.
- [ ] Present to the **Decision / Project Committee** for Go / No-Go authorization.
- [ ] Draft and sign off the **Project Manager Mission Charter (Mandate)**.

### Stage 1 Exit Gate

- **Milestone**: Scoping Note / Project Brief validated + Project Manager formally appointed (**Stop or Go**).

### Stage 1 Deliverables

1. **Project Study Package**: Initial Request, Opportunity & Feasibility summary, Envisaged Organization
   (`Project Brief.md` + `README.md` or `<Project Name>.md` Pivot Note).
2. **Project Manager Mission Charter**: Mandate, authority boundaries, Sponsor link, and target KPIs (section inside
   `Project Brief.md` or standalone `PM Mission.md` for large initiatives).

---

## Stage 2: Frame (`2-frame` — Structuring Project & Team)

### Stage 2 Objective

Structure the project, governance, team, schedule, budget, communication, and risk management before execution begins.
Answer six concrete questions: **What, Who, When, Where, How Much, How**.

### Stage 2 Checklist

- [ ] Re-validate objectives and measurable performance KPIs against the Stage 1 Brief.
- [ ] Establish the **Steering Committee** and **Project Tracking Sync** governance structure and cadence.
- [ ] Build the **Project Organization Chart** and identify workstream / sub-project leads if needed.
- [ ] Write individual **Role Missions / Collaboration Agreements** and confirm capacity with functional line managers.
- [ ] Define team operating rituals (meeting cadence, reporting format, decision escalation, WBS conventions).
- [ ] Author the **Functional Specification** (requirements, user needs, acceptance criteria).
- [ ] Build the **1-page Macro-Plan** (stages, major milestones, dependencies, critical path) and detailed WBS
      (`Action Plan WBS.md`).
- [ ] Build the **Project Budget** (capex/opex, resources, contingency) and confirm with Finance.
- [ ] Set up the **Project Dashboard / Reporting** format.
- [ ] Author the **Communication Plan** (audiences, messages, intent, channels, frequency).
- [ ] Build the **Risk Register** (incorporating lessons learned from prior projects).
- [ ] Run the **Kick-Off** meeting with the project team and key stakeholders/clients.

### Stage 2 Exit Gate

- **Milestone**: Steering Committee validates Scope, Functions/Requirements, Objectives & KPIs, Team & Capacity,
  Budget, and Macro-Plan (**Go / No-Go — Kick-Off**).

### Stage 2 Deliverables

1. **Project Plan**: Validated Objectives & KPIs, Project Org Chart, Team Missions, Macro-Plan & WBS
   (`Action Plan WBS.md`), Governance Cadence, Budget, Communication Plan, Risk Register.
2. **Functional Specification**: User requirements, functional scope, and acceptance thresholds (embedded in
   `Project Brief.md` for small projects or linked as `Functional Spec.md`).

---

## Stage 3: Build & Test (`3-build-test` — Creating & Validating the Solution)

### Stage 3 Objective

Define technical specifications, build or prototype the solution, test it against functional and performance criteria,
and iterate until acceptance criteria are met.

### Stage 3 Checklist

- [ ] Engage future end users / operational stakeholders early to validate workflows and usability.
- [ ] Author the **Technical Specification** (architecture, design blueprints, or bill of materials).
- [ ] Break down detailed tasks per workstream/domain and co-construct the execution schedule with the team.
- [ ] Design and prepare the **End-User Training & Change-Management Plan**.
- [ ] Build the prototype / solution increment.
- [ ] Execute technical verification, usage tests, and acceptance tests; measure results against KPIs.
- [ ] Remediate defects and refine the solution based on test results until criteria pass.

### Stage 3 Exit Gate

- **Milestone**: Steering Committee validates the tested solution (technical compliance, usage & acceptance tests
  passed) (**Go / No-Go** for deployment).

### Stage 3 Deliverables

1. **Solution / Prototype Package**: Finalized Functional Specification, Technical Specifications, Test & UAT Results
   (linked as `Technical Spec.md` / `Test Results.md` when needed), and Training Plan.

### Optional IT / Software Profile (7-Stage Expansion)

When `profile: it` in the Project Pivot Note frontmatter, **Project Management** runs continuously across all stages,
Stages 1–2 correspond to **Pre-Study + Commission Validation**, and **Stage 3** expands into three explicit sub-phases
tracked via the `substage` frontmatter field:

| Standard 5-Stage Lifecycle | IT / Software 7-Stage Mapping | `substage` Frontmatter Value | Focus & Gate |
| --- | --- | --- | --- |
| Cross-cutting | `1. Project Management` | *(continuous)* | Governance, planning, communication, risk & budget tracking |
| `1. Study` & `2. Frame` | `2. Pre-Study` + Commission Validation | `none` | Feasibility, scoping, architecture options, Kick-Off |
| `3. Build & Test` | `3. Design` | `3a-design` | Functional & technical design, UX, architecture sign-off |
| `3. Build & Test` | `4. Development` | `3b-development` | Implementation, integration, automated & technical checks |
| `3. Build & Test` | `5. UAT / Verification` | `3c-uat` | End-to-end user acceptance testing, performance, security, Go-Live readiness |
| `4. Deploy` | `6. Deployment` | `none` | Production release, training, rollout, hypercare, Touch Down |
| `5. Close` | `7. Closure` | `none` | Post-implementation review, runbook handover, team release |

### Optional Product / Physical Delivery Notes

For hardware, industrial, or physical product projects, Stage 3 and Stage 4 typically insert domain gates inside the
same 5-stage spine:

- Inside **Stage 3 (`Build & Test`)**: *Go Design* (design & legal/IP clearance) -> *Go Development* (target cost &
  lead-time confirmed) -> *Range / Prototype Review* (conforming prototypes & technical tests passed).
- Inside **Stage 4 (`Deploy`)**: *Go Production / Industrialization* (pre-series & master sample signed off, quality
  control sheet active, failure-mode action plans executed) -> *Go Shipment / Launch* (production compliant, launch
  communications live).

---

## Stage 4: Deploy / Touch Down (`4-deploy` — Rollout & Operational Readiness)

### Stage 4 Objective

Put the validated solution into live production or operations, train users, drive adoption, confirm real-world value,
and prepare seamless handover to the run/operations team.

### Stage 4 Checklist

- [ ] Deliver end-user training and distribute support/communication materials.
- [ ] Deploy or roll out the solution (pilot, phased waves, or general release).
- [ ] Communicate clearly and broadly to impacted users and stakeholders.
- [ ] Monitor rollout metrics, adoption, and early incidents; stabilize live operations.
- [ ] Prepare full operational handover (runbooks, SLAs, support ownership, maintenance procedures).
- [ ] Hold the **Touch Down** meeting with the project team and clients/stakeholders to showcase the delivered result
      and formally mark delivery completion.

### Stage 4 Exit Gate

- **Milestone**: Steering Committee validates live operational readiness and confirmed final value/gain (**Go / No-Go —
  Touch Down**).

### Stage 4 Deliverables

1. **Deployment Package**: Rollout Plan, Deployment & Adoption Reporting, User Training / Comms Assets, Operational
   Handover Readiness checklist.

---

## Stage 5: Close / Retrospective (`5-close` — Operations & Capitalization)

### Stage 5 Objective

Objectively evaluate project results against initial SMART objectives, capture lessons learned for future projects,
complete operational handover, evaluate contributions, and formally release the team.

### Stage 5 Checklist

- [ ] Evaluate final project performance against initial SMART objectives, KPIs, budget, and timeline.
- [ ] Run a **Lessons Learned / Retrospective** workshop with contributors (what worked, what hurt, reusable assets).
- [ ] Complete formal **Operational Handover** with the run/operations owners and sign off transfer of ownership.
- [ ] Review individual contributions and debrief functional line managers.
- [ ] Formally **disengage** project team members and close project accounts/rituals.
- [ ] Archive project artifacts in the Obsidian vault (`status: completed` or `cancelled`).

### Stage 5 Exit Gate

- **Milestone**: Steering Committee validates definitive project closure (**Close**).

### Stage 5 Deliverables

1. **Closure Dossier** (`Closure Retrospective.md`): Final Performance Evaluation, Lessons Learned / Capitalization
   Report, Operational Handover Sign-Off, and Team Debrief & Disengagement record.
