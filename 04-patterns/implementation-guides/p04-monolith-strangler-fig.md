# P4 — Long-Life Monoliths → Strangler Fig

**Disposition:** Refactor / Re-architect (Invest class) · **From:** A monolith with
high business value and long expected life · **To:** High-change capabilities carved
out behind an API facade, incrementally, while the core retires piece by piece.

This is the only pattern in the catalog that is intentionally slow and incremental —
resist the urge to plan it as a big-bang rewrite. It is funded by the owning division
with its own business case and is capacity-limited by design (see
[`../../03-standards-and-guardrails/disposition-framework.md`](../../03-standards-and-guardrails/disposition-framework.md)).

## When to use this pattern

- The application scored "Invest" in Stage-1 triage: high business value, long
  expected life, and it's custom (not a vendor product — see P9 for that case).
- The team has (or can get) a business case and dedicated funding — this is not a
  side effect of a replatform migration.
- There's a capability inside the monolith that changes often and would benefit from
  independent deployment — that capability is the first candidate to strangle out, not
  necessarily the "most important" one.

## The pattern, in one picture

```
Before:                          During (repeat per capability):        Eventually:
┌─────────────────┐              ┌─────────────────┐                    ┌─────────────────┐
│                 │              │   API Facade     │                    │   API Facade     │
│    Monolith      │   ──────▶   │  ┌────┬───────┐  │   ──────▶          │  ┌────┬────┬────┐│
│  (all capability) │              │  │ New │Monolith│ │                    │  │ Svc │ Svc │Svc ││
│                 │              │  │ Svc │(shrinking)│ │                    │  └────┴────┴────┘│
└─────────────────┘              └─────────────────┘                    └─────────────────┘
```

## Implementation steps

### 1. Put an API facade in front of the monolith first — before extracting anything

This is the step teams skip, and skipping it is why strangler-fig efforts stall: every
new consumer (mobile, partner API, a new internal service) must call through the
facade from day one, even while 100% of the traffic still routes to the monolith
underneath.

```yaml
# API Management route — all traffic through the facade, unconditionally
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: appid-04321-facade
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /$2
spec:
  rules:
    - host: api.internal.example.com
      http:
        paths:
          - path: /appid-04321(/|$)(.*)
            pathType: ImplementationSpecific
            backend:
              service: { name: monolith-appid-04321, port: { number: 8080 } }
```

### 2. Pick the first capability to extract by change frequency, not by importance

```bash
# Which modules/packages change most often — the strongest candidates to extract first
git log --since="6 months ago" --name-only --pretty=format: -- src/main/java \
  | grep -v '^$' \
  | sed -E 's|(src/main/java/com/example/[a-z]+/[a-z]+)/.*|\1|' \
  | sort | uniq -c | sort -rn | head -10
```

High change frequency + a clean-ish existing module boundary = the best first
extraction target. The most "important" module (often core ledger/transaction logic)
is usually the *last* thing you extract, not the first — it has the highest blast
radius and the least tolerance for early mistakes.

### 3. Extract the capability as a new service, with the facade routing to it

```yaml
# Facade routing after extracting "customer-notifications" —
# note only this path changed; every other capability still hits the monolith
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: appid-04321-facade
spec:
  rules:
    - host: api.internal.example.com
      http:
        paths:
          - path: /appid-04321/notifications(/|$)(.*)
            pathType: ImplementationSpecific
            backend:
              service: { name: notifications-svc, port: { number: 8080 } }
          - path: /appid-04321(/|$)(.*)
            pathType: ImplementationSpecific
            backend:
              service: { name: monolith-appid-04321, port: { number: 8080 } }
```

### 4. Keep the monolith's database as the source of truth until the extracted service earns its own

The most common strangler-fig failure is extracting a service *and* its own database
in one step, before verifying the boundary is right. Start with the new service
calling back into the monolith's existing database (or a read replica), and only
carve out an independent datastore once the capability boundary has proven stable in
production:

```java
// Notifications service — reads directly from the monolith's DB initially,
// via a narrow, explicitly-owned view, not by reaching into arbitrary tables.
@Repository
public interface NotificationPreferenceView extends JpaRepository<NotificationPreference, Long> {
    // Backed by a DB view the monolith team maintains, not a raw cross-service table read.
}
```

### 5. Retire the extracted code from the monolith — don't leave it as dead code

```bash
# After the facade routes 100% of notifications traffic to the new service
# and it's been stable for the agreed bake period, delete the old code path —
# leaving it "just in case" defeats the point and confuses the next person.
git rm -r src/main/java/com/example/appid04321/notifications/
```

### 6. Repeat, tracked as a program with a shrinking-monolith metric

```yaml
# Illustrative KPI tracked per extraction, not just "% migrated"
capability: customer-notifications
extracted_on: 2026-03-15
facade_cutover_pct: 100
monolith_loc_removed: 4200
independent_datastore: false   # tracked separately — still phase 4 above
```

## Guardrail checklist

- [ ] G4 — disposition record references pattern P4, and each extracted capability is
      tracked as its own line item, not folded into one giant "monolith migration" record
- [ ] G6 — this is a deliberate paved-road deviation from simple replatform; if the
      team is tempted to skip the facade step to "go faster," that's an anti-pattern,
      not a shortcut
- [ ] G9 — new services extracted stay in the same cloud as the monolith until a
      capability's placement is independently justified
- [ ] G11 — facade emits routing metrics per capability, so "% of traffic still hitting
      the monolith" is a number the team can actually see, not a guess

## Common pitfalls

- **Extracting a service and a database in the same step.** See step 4 — this couples
  two risky changes together and makes rollback much harder.
- **Choosing the highest-value capability first** instead of the highest-change-frequency
  one. The highest-value capability is usually the one you can least afford to get
  wrong on your first attempt at this pattern.
- **No facade, or a facade that isn't mandatory from day one.** Retrofitting a facade
  after several ad-hoc integrations already exist means untangling direct-to-monolith
  callers later, which is strictly harder than requiring the facade from the start.
- **Treating this as a fixed-duration project.** Strangler fig is a standing practice
  for a long-life application, not a single migration wave — budget and capacity for it
  accordingly (see the "capacity-limited by design" note in the disposition framework).

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md)
- [`../../03-standards-and-guardrails/disposition-framework.md`](../../03-standards-and-guardrails/disposition-framework.md) — disposition rule 5 (Refactor/Re-architect)
- [`p06-integration-esb-mq.md`](p06-integration-esb-mq.md) — the facade itself is often
  built using the API-led integration pattern
