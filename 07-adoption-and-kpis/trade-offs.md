# Trade-Offs Leadership Must Consciously Accept

Every position in this framework gains something and gives something up. Naming the
trade-off explicitly is what separates a considered position from an accidental one.

| Trade-off | What is gained | What is given up / mitigated how |
|---|---|---|
| Modernize-first vs. speed of DC exit | Real TCO reduction; apps that benefit from cloud rather than merely reside in it | Slower footprint reduction than mass rehost. Mitigation: replatform (not refactor) as the default keeps per-app effort in weeks; retire/consolidate shrinks the footprint in parallel with zero engineering. |
| Lightweight governance vs. control depth in a regulated bank | Throughput at large portfolio scale; no review-board bottleneck; fewer shadow workarounds | Less human inspection per app. Mitigation: automated policy enforcement is stronger evidence to examiners than meeting minutes; enhanced review is retained for tier-1/SOX/NPI-heavy apps. |
| Two clouds vs. operational complexity | Commercial leverage; best-of-breed capability per cloud; credible exit posture for regulators | Duplicate platform engineering, security tooling, and skills. Mitigation: primary-cloud stance, one SIEM/monitoring stack, shared Terraform/pipeline tooling, workload-class boundaries. |
| Cloud-native services vs. portability | Managed-service economics and operational offload — the core of the savings case | Per-service lock-in. Mitigation: containers as the default compute for custom Java (portable by construction); documented exit notes for tier-1 services; accept lock-in consciously per workload, never abstract everything. |
| Central migration factory vs. division autonomy | Industrialized, cheap, consistent replatforms; pattern reuse | Divisions cede scheduling control. Mitigation: divisions own dispositions and refactor priorities; factory capacity allocation is transparent at the Council. |
| Commitment discounts vs. flexibility | 20–40%+ savings via reservations/committed use | Reduced ability to shift spend between clouds mid-term. Mitigation: laddered commitments, central FinOps managing coverage ratios, annual re-negotiation aligned to the migration curve. |
| Aggressive retirement vs. business disruption | The cheapest megawatts are the ones never migrated | Business pushback on beloved-but-idle apps. Mitigation: usage evidence from discovery, Council air cover, read-only archive pattern (P11) for data-retention-only needs. |
| Rehost prohibition vs. pragmatism | Prevents cost transfer masquerading as transformation | Occasional genuine need for a fast bridge. Mitigation: the exception path exists (guardrail G13) — bounded, evidenced, and time-boxed. |

## Why this table exists as a standalone artifact

A guardrail catalog on its own reads as a set of arbitrary rules. This table is the
answer to "why not just do X instead" for the eight most common objections a
Council member, a division CIO, or an auditor will raise. Point here before
re-litigating a trade-off that's already been consciously accepted.
