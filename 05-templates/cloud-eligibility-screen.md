# The Cloud Eligibility Screen (15 Questions)

The screen is the instrument division-facing EAs run on every application before
migration (see
[`00-governance/workforce-and-skills-transition.md`](../00-governance/workforce-and-skills-transition.md)
for the five-business-day SLA). It compresses the entire framework into fifteen
answerable questions; the disposition register stores the answers as the audit
record.

**Outcome logic:**

- All fifteen pass → paved road, no further review.
- One to three conditional fails → remediation plan with EA sign-off.
- A hard fail on Q1, Q2, Q8, or Q14 → escalate to ARB-lite.

| # | Question | Anchor |
|---|---|---|
| 1 | Is a formal disposition record with a target pattern reference on file? | G4 |
| 2 | Is data classification recorded, with NPI/PCI controls (customer-managed-key encryption, tokenization) specified in the target design? | R2 |
| 3 | Is the application in SOX/ICFR scope — and if so, is the pipeline change-evidence path confirmed? | R7 |
| 4 | Are records-retention and legal-hold obligations met by the target design? | P11 |
| 5 | For SaaS targets: is the third-party risk assessment complete? | R4 |
| 6 | Are OS, runtime, and middleware versions supported on the target platform (or upgraded as part of the move)? | Assessment dimensions |
| 7 | Can the application be containerized (externalizable config, no OS-level coupling) — and if not, why is the chosen pattern right? | P1–P3 |
| 8 | Are all latency-coupled dependencies (database, integrations, batch chains) placed in the same cloud and the same wave? | G9 |
| 9 | Is there mainframe adjacency — and does latency tolerance survive the move? | Disposition framework, "hollow the core" |
| 10 | Are software licenses valid for cloud deployment (BYOL confirmed, or replacement priced in)? | Assumptions register, A9 |
| 11 | Is a named application owner and target-platform support model confirmed? | Assessment dimensions |
| 12 | Is observability ready — golden signals, structured logs, cost telemetry wired to the standard stack? | G11 |
| 13 | Is the resilience tier declared with RTO/RPO, and does the target design meet it? | R5 |
| 14 | Does the TCO case show the move serves the cost and footprint objectives (or an approved exception exists)? | G13 |
| 15 | Is source decommission scheduled and funded within 60 days of cutover? | G10 |

## Governance of the screen itself

The screen is reviewed quarterly by the Council: questions are added or retired based
on exception patterns — if the same waiver keeps recurring, either the estate has a
systemic gap or the screen is asking the wrong question. Treat the screen as a living
artifact, not a fixed form.
