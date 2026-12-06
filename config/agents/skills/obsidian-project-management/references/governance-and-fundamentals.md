# Project Governance, Roles & 3 Continuous Fundamentals

Detailed reference covering objective setting, stakeholder roles, involvement curves, and the 3 continuous project
management fundamentals (**Communicate**, **Plan**, **Track & Steer**) practiced across all 5 lifecycle stages.

---

## 1. Objectives, Meaning & Iron Triangle

### Purpose ("The Why")

Projects succeed when the team rallies around a shared destination rather than isolated task lists. Always state the
business or user impact in 1–2 plain sentences at the top of the Project Pivot Note.

### SMART Objectives

Every project objective must be **Sponsor-validated**, **team-shared**, and **SMART** (*"Unclear objectives lead to
precise mistakes"*):

- **S — Specific (Simple)**: Unambiguous outcome; one clear intent per objective.
- **M — Measurable**: Quantified metric, threshold, or binary acceptance criterion.
- **A — Achievable (Ambitious yet attainable)**: Challenging enough to create value, realistic given capabilities.
- **R — Realistic**: Grounded in available budget, team capacity, and organizational constraints.
- **T — Time-bound**: Anchored to an explicit target date or milestone.

### Cost / Time / Quality Priority Triangle

At project start, explicitly **rank** the three constraints with the Sponsor (`1 = Fixed / Non-negotiable`,
`2 = Target / Protect`, `3 = Flexible / Trade-off lever`):

| Constraint | What It Governs | Example Trade-Off Rule |
| --- | --- | --- |
| **Quality / Scope** | Functional completeness, reliability, compliance, user KPIs | If ranked `#1`, never cut core acceptance criteria; adjust scope phasing, budget, or deadline instead |
| **Time (Schedule)** | Hard launch date, regulatory cutoff, market window | If ranked `#1`, use retro-planning and protect the critical path; trade secondary scope or add capacity |
| **Cost (Budget)** | Capex/opex envelope, headcount/effort cap, target unit cost | If ranked `#1`, cap spend strictly; narrow scope or extend timeline to stay within budget |

Record the agreed ranking in the Pivot Note frontmatter (e.g., `priority_triangle: "1-quality, 2-time, 3-cost"`) so
every Steering Committee arbitration refers back to the same baseline.

---

## 2. Roles, Governance & Involvement Dynamics

### Core Project Roles

| Role | Accountability | Key Actions |
| --- | --- | --- |
| **Executive Leadership** | Strategic alignment | Acts as Sponsor for company-wide strategic initiatives |
| **Project Sponsor** | Project owner, primary client, final decision-maker, budget holder | Decides Go/No-Go to launch, defines objectives, validates budget & schedule, arbitrates conflicts; may appoint a **Delegated Sponsor** |
| **Project Manager (PM)** | Single captain accountable for Quality/Scope, Cost, and Time | Advises Sponsor on early deliverables, defines & runs decision governance, coordinates workstreams, tracks facts, drives decisions |
| **Workstream Lead** | Delegated delivery owner for a specific domain/work package | Leads assigned lot (e.g., IT coordination, change management, engineering, procurement) under the PM's overall authority |
| **Project Team Member** | Sole owner of assigned technical/functional deliverable(s) | Brings domain expertise, executes assigned deliverables, consults internal/external experts, reports factual status in Tracking Syncs |
| **Functional Line Managers** | Resource capacity & craft quality | Validate contributor availability via Mission Charters, embed project goals into individual objectives, co-evaluate team members at closure |
| **Finance Controller** | Economic rigor (Sponsor partner) | Monitors ROI, profitability, cost targets, and budget adherence |
| **End User / Client** | Final recipient of the solution | Participates in Study (needs), Build & Test (usage/UAT), Deploy (training/adoption), and Final Validation |

### Project Manager Leadership Posture

Leading a project team means **guiding, not coercing**. High-trust teams expect a PM to:

- Stay hands-on and help unblock work when needed.
- Communicate clearly, proactively, and transparently.
- Recognize contributions and hold people fairly accountable.
- Own project responsibilities without deflecting blame.
- Track progress factually, make timely decisions, and escalate early when Sponsor decisions are required.
- Listen actively and follow through with action.

### Involvement Dynamics & Stage-by-Role Matrix

Two structural laws govern project effort over time:

1. **Rising Team Workload**: As the project moves from Study to Execution/Deployment, the project team's workload rises
   sharply while the PM's direct upfront shaping effort transitions into coordination and steering.
2. **Shrinking Maneuverability**: As the project advances, the PM's room for maneuver narrows and the cost of change
   rises—investing rigor in Stages `1` and `2` creates the highest leverage.

| Stage | Executive Leadership | Sponsor | Project Manager | Project Team | Line Managers | Client / End User |
| --- | --- | --- | --- | --- | --- | --- |
| `1. Study` | X *(strategic)* | X | X | | | X |
| `2. Frame` | | X | X | X | X | |
| `3. Build & Test` | | | X | X | X | X |
| `4. Deploy` | | X | X | X | | X |
| `5. Close` | | X | X | X | X | X |

---

## 3. Continuous Fundamental 1: Communicate

Communication aligns goals, builds team identity (give the project a recognizable name), informs stakeholders, and
drives change adoption.

### The 5 Rules of Effective Project Communication

1. **Why (Intent)**: Convey meaning rather than micro-details. Explicitly label every communication's purpose:
   - **`For Action`**: Recipient must perform a concrete task by a deadline.
   - **`For Information`**: Recipient needs visibility; no immediate action required.
   - **`For Decision`**: Recipient must choose among explicit options by a deadline.
2. **What (Content)**: Keep messages short, simple, and backed by concrete numbers/KPIs. Enforce the **`1 topic / 1
   message / 1 audience`** rule.
3. **Who (Sender)**: Anyone may communicate within their area of ownership; cross-functional communication is
   encouraged; the PM remains the primary project communication vector.
4. **When (Timing)**: Adapt cadence to the project stage. Communicate proactively when things go wrong (*"Not
   communicating is already communicating"*). Start with a small core circle in Stages `1–2` and expand progressively to
   broad user audiences in Stage `4`.
5. **How (Medium & Clarity)**: Match channel and format to audience and stage. Use the **reformulation check** on high-
   stakes messages to verify shared understanding.

### Audience-Simplicity Law

As time advances and the number of recipients increases, **message complexity must drop sharply**:

- *Early stage (core project team)*: Detailed rationale, requirements, constraints, trade-offs.
- *Mid stage (broader organization / partner teams)*: 3 core benefits, rollout timeline, operational impact.
- *Deployment stage (all end users / clients)*: 1 crisp headline value proposition + exact action required.

---

## 4. Continuous Fundamental 2: Plan

Planning animates the team, aligns stakeholders, and enables factual steering.

### Essential Elements of a Plan

Every project plan must include five elements:

1. **Stages** (`1` to `5`, non-overlapping).
2. **Tasks, Effort (workload), and Named Owners**.
3. **Start Dates, End Dates, and Durations**.
4. **Task Dependencies** (predecessors / successors).
5. **Milestones (Gates)** (Kick-Off, Go/No-Go gates, Touch Down, Close).

### Two Planning Approaches

| Approach | When to Use | Characteristics |
| --- | --- | --- |
| **Retro-planning** *(backward from deadline)* | Hard, non-negotiable delivery date (event, regulatory cutoff, site opening) | High mobilizing energy; requires strict dependency control and often higher resource capacity |
| **Forward planning** *(step-by-step from start)* | High timeline uncertainty or exploratory scope (R&D, innovation, unfamiliar tech) | Progressive discovery; schedule tightens as unknowns are resolved |

### Co-Construction, Critical Path & Optimization

- **Co-Construct for Ownership**: Build the plan *with* the project team—never in isolation—so every contributor owns
  their commitments. The PM remains accountable for holding each owner to their deadlines.
- **Critical Path**: The longest chain of dependent tasks with zero float determining total project duration. Any slip
  on a critical-path task pushes the final delivery date. Always flag critical-path tasks in `Action Plan WBS.md`.
- **4 Schedule Optimization Levers**:
  1. **Add resources** to genuinely divisible tasks *(respect Brooks's Law: non-divisible tasks cannot be linearly
     compressed by throwing people at them)*.
  2. **Anticipate tasks** (start prerequisites as early as safe).
  3. **Parallelize independent workstreams**.
  4. **De-scope or remove non-essential tasks** *(always log the associated risk and get Steering approval if scope
     objectives change)*.
- **Maintenance & Format**:
  - Update the plan regularly (**at least monthly**; bi-weekly or weekly during high-tempo phases).
  - Always maintain a **1-page Macro-Plan** in a universally readable format (Markdown table + Mermaid Gantt in
    Obsidian) rather than locking it inside an obscure tool nobody reads.

---

## 5. Continuous Fundamental 3: Track & Steer

Tracking and Steering are **distinct, complementary, and inseparable**—neither works without the other. Both span
technical, financial, human, and communication dimensions across the full lifecycle.

- **Tracking (*Past / Factual*)**: Looking in the rear-view mirror to check what was planned vs. what happened
  (**Done / Not Done**). Applies to every actor—Sponsor, PM, and team members alike.
- **Steering (*Future / Decisions*)**: Looking forward through the windshield, using factual tracking to make or
  trigger decisions, adjust schedule/budget/scope, and absorb unforeseen events (*"Track and steer = make decisions,
  trigger decisions, and make them succeed"*).

### Project Tracking Sync vs. Steering Committee

| Dimension | Project Tracking Sync (*Operational — The "How"*) | Steering Committee (*Strategic — The "What"*) |
| --- | --- | --- |
| **Purpose** | Two-way team alignment; factual **Done / Not Done** check; operational adjustments on **How** to deliver | Forward-looking corrective actions; upward/downward reporting; alerts & arbitration; decisions altering **What** (Cost, Time, Quality, Scope) and stage-gate **Go / No-Go** |
| **Decision Authority** | Autonomous as long as validated Cost/Time/Quality objectives remain intact | Required whenever objectives, budget, deadline, or scope must change, or at every stage gate |
| **Core Content** | Factual debrief of Action Plan; cross-workstream dependencies; operational decisions | Status summary (Health/KPIs); explicit problem statements + **decision options with recommendations** |
| **Format** | Team meeting or 1:1 workstream syncs | Formal committee |
| **Typical Cadence** | Variable by stage (typically **bi-weekly**) | Variable by stage/risk (typically **bi-monthly**, and **mandatory at every stage gate**) |
| **Participants** | PM + Workstream Leads + Project Team Members | PM + Sponsor (+ Delegated Sponsor) + Functional Line Managers (+ Finance Controller) |
| **Duration** | ~1 hour | ~1 hour |
| **Preparation** | Agenda sent ahead of time | Agenda **+ concrete solution options** sent ahead of time |
| **Follow-Up (Minutes)** | Sent by **D+1** — updates Action Plan (`Action Plan WBS.md`) | Sent by **D+1** — updates Status Report & Decision Log in Pivot Note |

### Cadence & Drift Control (Sawtooth / "Factory Roof" Rule)

Variance between planned work and actual execution accumulates linearly between check-ins and resets at each review,
forming a sawtooth curve:

- **Rule**: To **cut maximum drift in half, double the tracking frequency** (e.g., move from monthly to bi-weekly, or
  bi-weekly to weekly during critical-path execution or Stage 4 rollout).
- **Trigger to tighten cadence**: Approaching a hard milestone, critical-path slip > 10%, new high-severity risk, or
  multi-team handoff phase.
