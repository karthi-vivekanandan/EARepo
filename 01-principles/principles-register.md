# Architecture Principles Register

Twelve principles. Every guardrail in
[`03-standards-and-guardrails/`](../03-standards-and-guardrails/README.md) and every
pattern in [`04-patterns/`](../04-patterns/README.md) should be traceable to one of
these. If a proposed guardrail or pattern can't be justified by a principle here,
either propose the principle first or reconsider the guardrail.

---

### AP1 — Cost and footprint reduction are the objective; cloud presence is not

**Statement:** Every disposition, pattern, and placement decision is evaluated against
run-rate TCO reduction and on-premises footprint reduction. "The application now runs
in the cloud" is not, by itself, a success criterion.

**Rationale:** Cloud list-price compute running 24×7 at on-premises utilization
patterns, plus egress, plus unchanged licenses and unchanged operations, routinely
costs more than the depreciated on-prem hardware it replaces. Without this principle,
a migration program can hit 100% "migrated" and still fail its chartering objective.

**Implications:** TCO is measured as infrastructure + licenses + operations +
migration amortization — never infrastructure spend alone (see AP9). Savings are
recognized only on decommission evidence, not on cutover (guardrail G12).

---

### AP2 — Retire, consolidate, and repurchase before any migration engineering is spent

**Statement:** For every application, the zero-engineering dispositions (Retire,
Consolidate, Repurchase) are ruled out, in that order, before any migration or
modernization effort is authorized.

**Rationale:** The cheapest megawatt is the one never migrated. At portfolio scale,
migration engineering capacity is the scarcest resource; spending it on an application
that should have been retired is not a neutral cost, it's a foregone opportunity to
migrate something that actually needs it.

**Implications:** See the ordered decision tree in
[`03-standards-and-guardrails/disposition-framework.md`](../03-standards-and-guardrails/disposition-framework.md).
Target: harvest 15–25% of the portfolio through retirement alone.

---

### AP3 — Replatform is the default economic path; refactor is capacity-limited; rehost is an exception

**Statement:** For the custom application estate, replatform (containerize, externalize
config, adopt a managed database) is the default disposition. Refactor/re-architect is
reserved for high-value, long-life applications and is funded by the owning division.
Rehost requires an approved, time-boxed exception.

**Rationale:** Replatform captures most of the cloud benefit (elasticity, managed
operations, data-center exit) at a fraction of refactor cost, without the unbounded
engineering effort of a rewrite. Rehost without justification transfers cost rather
than reducing it — see AP1.

**Implications:** Guardrail G13 blocks unjustified rehost. See
[`04-patterns/pattern-catalog.md`](../04-patterns/pattern-catalog.md) for the
replatform pattern set (P1–P3, P5, P10, P11) and
[`06-decision-records/adr-0001-modernize-first-replatform-default.md`](../06-decision-records/adr-0001-modernize-first-replatform-default.md).

---

### AP4 — One application family, one cloud

**Statement:** An application and its latency-coupled dependencies (database,
integration tiers, batch chains) are placed in a single cloud as a unit. They are
never split across Azure and GCP.

**Rationale:** Chatty tiers split across clouds incur latency and egress cost that
erodes the savings case, and it multiplies the operational surface the program has to
secure and support.

**Implications:** Enforced as guardrail G9. See
[`06-decision-records/adr-0003-one-cloud-per-application-family.md`](../06-decision-records/adr-0003-one-cloud-per-application-family.md).

---

### AP5 — Decommission on a fixed clock, not on convenience

**Statement:** On-premises source systems are powered off within a fixed window
(default 60 days) after a successful cutover. A migration is not complete, and the
team is not credited, until the source is decommissioned.

**Rationale:** Savings and footprint reduction (AP1) are only real once the source
system stops costing money and occupying space. A migration program that migrates
without decommissioning creates the appearance of progress while the cost base stays
flat.

**Implications:** Enforced as guardrail G10/G12. Records-retention and legal-hold
obligations must be proven — restore-tested — on the target before the source is
powered off (see [`02-reference-models/`](../02-reference-models/README.md), data
architecture).

---

### AP6 — A written exit and portability posture is required per cloud

**Statement:** For each cloud and each tier-1 service, there is a documented exit
strategy: data export format, tested restore procedure, substitution options, and
contractual termination assistance.

**Rationale:** US regulatory expectations for outsourced technology (FFIEC, interagency
third-party risk guidance) require a credible substitution posture, not just a
disaster-recovery plan. This is also basic commercial hygiene against vendor lock-in
risk.

**Implications:** Enforced as guardrail R3, reviewed annually at Council level (R8 for
concentration risk). See [`03-standards-and-guardrails/guardrail-catalog-regulatory-risk.md`](../03-standards-and-guardrails/guardrail-catalog-regulatory-risk.md).

---

### AP7 — Automate the rules, review the exceptions

**Statement:** Governance decisions that can be codified as a rule are enforced
automatically in the pipeline or cloud control plane. Human review time is reserved
for genuine exceptions, not standard-pattern adoption.

**Rationale:** A portfolio of thousands of applications cannot be governed by a review
board processing them one at a time without becoming the program's bottleneck — and a
bottleneck invites shadow IT.

**Implications:** See [`00-governance/operating-model.md`](../00-governance/operating-model.md).
Deviation from an automated rule requires a time-boxed exception (
[`00-governance/exception-management.md`](../00-governance/exception-management.md)).

---

### AP8 — Rationalize by business capability, not by application, one division at a time

**Statement:** Before application-level disposition begins, each division's
applications are mapped to a shared business capability model, and a convergence
target is agreed per capability.

**Rationale:** Deciding 4,000 individual application dispositions independently
faithfully re-creates today's duplication in the cloud — it just makes the duplication
more expensive to run. A capability anchor is what lets EA set a consolidation target
divisions actually recognize themselves in.

**Implications:** See [`02-reference-models/bian-capability-model.md`](../02-reference-models/bian-capability-model.md).
The Consolidate disposition rule executes targets set at the capability level, not
targets invented per application.

---

### AP9 — Total cost of ownership, never infrastructure spend alone, is the unit of measure

**Statement:** Cost reduction is measured on infrastructure + licenses + operations +
migration amortization, compared against a captured pre-migration baseline.

**Rationale:** Measuring infrastructure cost alone makes rehost look artificially
attractive (it moves compute cost while hiding license and operational cost) and
hides the operating-model savings that managed services and automation actually
deliver.

**Implications:** The FinOps baseline (per-application TCO) is a Wave-0 deliverable —
see [`07-adoption-and-kpis/savings-model.md`](../07-adoption-and-kpis/savings-model.md).
Without it, the program cannot prove its own chartering objective.

---

### AP10 — Data crosses clouds only through governed products, never through ad-hoc links

**Statement:** Analytical data crossing cloud boundaries does so only as a governed
data product: published schema, quality SLOs, data classification, and lineage
captured in the pipeline. Direct database links and ad-hoc extracts across clouds are
blocked.

**Rationale:** Ad-hoc cross-cloud data access is invisible to governance, invisible to
cost attribution, and is how a "one cloud per application family" principle (AP4)
quietly erodes in practice.

**Implications:** Enforced by guardrail G9's placement rule plus the data-domain
governance in [`02-reference-models/placement-decision-model.md`](../02-reference-models/placement-decision-model.md).
Every data domain has a named owner and exactly one declared system of record.

---

### AP11 — AI and agentic workloads run on a designated platform, never as point solutions

**Statement:** Production AI and agentic workloads run only on the designated AI
platform(s) for their data gravity. No production AI workload is approved
case-by-case outside that platform.

**Rationale:** AI adoption is the fastest-growing source of ungoverned cloud spend and
risk; a platform position with shared, pre-approved components (model gateway,
grounding on governed data products, tool allowlists, evaluation harnesses) scales
governance the same way the paved road scales migration governance (AP7).

**Implications:** See [`04-patterns/ai-and-agentic-workloads.md`](../04-patterns/ai-and-agentic-workloads.md).
Every AI use case passes the standard eligibility screen plus an AI addendum (model
risk tier, data grounding source, named accountable human), consistent with model-risk
management expectations (SR 11-7).

---

### AP12 — A parked decision is not a permanent one

**Statement:** Every "Retain" disposition — including the core banking/mainframe
estate — carries a mandatory revisit date. Retain is a scheduling decision, not a
verdict.

**Rationale:** Hard blockers (regulatory pinning, unsupported dependencies, negative
cloud TCO) are frequently time-bound, not permanent. Treating Retain as final removes
the pressure to revisit it as conditions change, and quietly grows the on-premises
footprint the program is chartered to shrink (AP1).

**Implications:** See [`03-standards-and-guardrails/disposition-framework.md`](../03-standards-and-guardrails/disposition-framework.md)
(5.5, hollowing the core) and
[`06-decision-records/adr-0004-mandatory-decommission-window.md`](../06-decision-records/adr-0004-mandatory-decommission-window.md).
