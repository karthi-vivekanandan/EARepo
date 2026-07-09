# Disposition Record Template

Required by guardrail **G4** — no migration proceeds without one. One record per
application.

```markdown
## Application: _[Name / CMDB ID]_

**Division:** _[Owning division]_
**Business capability:** _[BIAN-aligned capability — see 02-reference-models/bian-capability-model.md]_
**Application owner:** _[Named individual]_
**Date created / last updated:** _[YYYY-MM-DD]_
**Assessed by:** _[Division architect / EA reviewer]_

### Stage 1 — TIME classification
- [ ] Tolerate  - [ ] Invest  - [ ] Migrate  - [ ] Eliminate

### Stage 2 — Assessment scores
| Dimension | Score / notes |
|---|---|
| Business value & lifespan | |
| Technical fit & health | |
| Data sensitivity & compliance | |
| Interdependencies | |
| Licensing & contracts | |
| Cost profile (current TCO) | |

### Disposition
**Disposition (7R):** _[Retire / Consolidate / Repurchase / Refactor / Replatform / Retain / Rehost]_
**Target pattern reference:** _[P## — see 04-patterns/pattern-catalog.md]_
**Target cloud:** _[Azure / GCP]_ — **Rationale:** _[placement factor(s) that decided it]_

### Compliance gates
- **Data classification:** _[public / internal / confidential / NPI / PCI]_
- **SOX/ICFR scope:** _[Y/N — if Y, change-evidence path confirmed: Y/N]_
- **Resilience tier & RTO/RPO:** _[tier, RTO, RPO]_
- **Records retention / legal hold obligations:** _[met by target design: Y/N]_

### If Retain
**Revisit date:** _[YYYY-MM-DD — mandatory, see principle AP12]_
**Blocking reason:** _[regulatory pinning / unsupported dependency / negative TCO / other]_

### If Rehost
**Justification:** _[hard exit event / evidenced TCO reduction ≥20–30%]_
**Funded modernization commitment date (≤18 months):** _[YYYY-MM-DD]_
**Guardrail G13 exception approved by:** _[ARB-lite reference]_

### Decommission
**Target cutover date:** _[YYYY-MM-DD]_
**Decommission-by date (cutover + 60 days):** _[YYYY-MM-DD]_
**Decommission evidence link:** _[to be completed post-cutover — required before savings are recognized, guardrail G12]_
```
