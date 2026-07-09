# Guardrail Catalog — Regulatory and Risk (R1–R8)

Cloud does not change an organization's obligations; it changes how they are
evidenced. For a US regional bank, the key anchor points are:

- **FFIEC IT Examination Handbooks** (especially Outsourcing Technology Services;
  Architecture, Infrastructure & Operations) — cloud is examined as outsourced
  technology; the bank retains accountability for controls it delegates to the cloud
  service provider.
- **Interagency Guidance on Third-Party Relationships** (OCC/Fed/FDIC, 2023) — every
  cloud provider and SaaS repurchase is a third-party relationship requiring
  risk-based due diligence, contract provisions (audit rights, incident notice,
  subcontracting, termination), and ongoing monitoring proportionate to criticality.
- **GLBA Safeguards Rule** — non-public personal information (NPI) must be identified
  (data classification is a precondition to migration — see G4), encrypted,
  access-controlled, and covered by the written information security program across
  both clouds.
- **SOX** — applications in ICFR scope carry change-control and evidence requirements
  into the pipeline; migration itself is a SOX-relevant change for those systems.
- **BSA/AML and records retention** — retention and legal-hold capabilities (immutable
  storage) must be proven before decommissioning source systems.

## Regulatory guardrails

| ID | Guardrail | Enforcement |
|---|---|---|
| **R1** | Region allowlist: US regions only on both clouds; no resources outside allowlisted regions. | Cloud policy engine deny — automatic |
| **R2** | Data classification recorded before migration; NPI/PCI data encrypted with customer-managed keys; tokenization where mandated. | Pipeline gate: no disposition record + data class, no deploy |
| **R3** | Exit strategy documented per cloud and per tier-1 service: data export format, tested restore, substitution options, contractual termination assistance. | Council-owned artifact; reviewed annually; examiner-ready |
| **R4** | TPRM assessment completed for every SaaS repurchase and for each cloud provider at the relationship level; criticality-tiered ongoing monitoring. | ARB-lite checklist gate on Repurchase disposition |
| **R5** | Resilience tiering: tier-1 apps multi-region with tested failover and declared RTO/RPO; tier-2 multi-AZ minimum; recovery tests evidenced annually. | Disposition record field + DR test calendar |
| **R6** | Logging/audit: all control-plane and data-access logs from both clouds stream to the central SIEM; retention per records schedule. | Landing-zone default — automatic |
| **R7** | SOX-scoped apps: segregation of duties and change evidence enforced in the pipeline; migration cutovers follow the ICFR change process. | Pipeline policy + internal audit liaison |
| **R8** | Concentration risk register: mapping of critical business services to cloud provider and region, reviewed by the Council and reportable to the board risk committee. | Council quarterly review |

## Scaling to a heightened-standards institution (G-SIB variant)

The catalog above is calibrated for a regional bank. For an institution supervised
under OCC Heightened Standards (12 CFR 30, Appendix D) — or a regional bank that wants
examiner-grade rigor from day one — the same framework carries four uplifts:

1. **Three lines of defense, mapped.** Guardrails-as-code is first-line control
   execution; the EA/risk partnership that owns the catalog is the second line;
   internal audit tests the automation itself, not sampled meeting minutes. Every
   control emits timestamped, replayable evidence — in a consent-order environment,
   "the pipeline blocked it" must be provable, not asserted.
2. **Operational resilience.** Resilience tiering (R5) extends to impact tolerances:
   for each critical operation, the maximum tolerable disruption is declared and
   intra-cloud failover is tested against it annually. The cross-cloud substitution
   posture (R3) is evidenced for the tier-0 set, not merely documented.
3. **Resolution and concentration.** The critical-services-to-provider mapping (R8)
   feeds resolution-planning data requirements, and concentration-risk reporting moves
   from annual Council review to **quarterly board risk committee reporting**,
   anticipating supervisory focus on third-party concentration.
4. **Scale calibration.** At this scale the portfolio may be several times larger. The
   model federates by division precisely so throughput scales linearly — more
   divisions, more division architects, the same guardrail set. What must **not**
   scale is the exception rate: aging exceptions become a board-visible metric in this
   variant (see [`00-governance/exception-management.md`](../00-governance/exception-management.md)).
