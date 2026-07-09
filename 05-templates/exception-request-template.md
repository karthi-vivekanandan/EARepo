# Exception Request Template

For submission to ARB-lite (see
[`00-governance/exception-management.md`](../00-governance/exception-management.md)).
Every exception must be time-boxed, owned, and carry a remediation plan — a request
missing any of the three sections below should be returned, not reviewed.

```markdown
## Exception Request: _[short title]_

**Application(s) affected:** _[name(s) / CMDB ID(s)]_
**Requested by:** _[name, division]_
**Date submitted:** _[YYYY-MM-DD]_

### What guardrail or pattern this deviates from
_[e.g., "G13 — rehost without a hard exit event or evidenced ≥20-30% TCO reduction"]_

### Why the standard path doesn't fit
_[concrete, evidenced reason — not "it's faster this way"]_

### Time-box
**Expiry date:** _[YYYY-MM-DD — default 12 months from approval]_
**What happens at expiry:** _[remediated to standard path / escalated to formal risk acceptance]_

### Named owner
_[individual accountable for remediation — not a team distribution list]_

### Remediation plan
_[concrete steps and dates to bring the application back onto the standard path before expiry]_

### Risk acceptance fallback
_[if remediation is not expected to be possible by expiry, name the CRO-function owner who will hold this as a formal risk acceptance — see principle: no permanent exceptions]_

---
**ARB-lite decision:** _[Approved / Approved with conditions / Rejected]_
**Conditions (if any):**
**Council ratification date (monthly):**
```
