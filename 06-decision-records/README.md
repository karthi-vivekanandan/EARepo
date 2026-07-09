# 06 — Decision Records

Architecture Decision Records (ADRs) capturing this framework's own key architectural
positions — the decisions that, if reversed, would ripple through every other folder
in this repository.

## Contents

| ADR | Decision |
|---|---|
| [`adr-0001-modernize-first-replatform-default.md`](adr-0001-modernize-first-replatform-default.md) | Replatform, not rehost or refactor, is the default economic path for the custom application estate |
| [`adr-0002-retire-consolidate-before-migrate.md`](adr-0002-retire-consolidate-before-migrate.md) | Zero-engineering dispositions are exhausted before any migration engineering is spent |
| [`adr-0003-one-cloud-per-application-family.md`](adr-0003-one-cloud-per-application-family.md) | An application family is never split across Azure and GCP |
| [`adr-0004-mandatory-decommission-window.md`](adr-0004-mandatory-decommission-window.md) | On-premises decommission happens on a fixed clock, and savings are recognized only on that evidence |
| [`adr-0005-primary-cloud-designation.md`](adr-0005-primary-cloud-designation.md) | A primary cloud is designated for the transactional estate rather than symmetric dual-cloud use |

## Why these five

Every other guardrail, pattern, and template in this repository is downstream of one
of these five positions. If you're evaluating whether a proposed change to the
framework is a *refinement* or a *reversal*, check whether it's consistent with the
ADR it traces back to — a refinement extends the reasoning in "Consequences"; a
reversal requires a new ADR that supersedes it (see
[`../05-templates/adr-template.md`](../05-templates/adr-template.md)).
