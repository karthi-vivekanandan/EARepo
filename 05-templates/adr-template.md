# Architecture Decision Record Template

See [`06-decision-records/`](../06-decision-records/README.md) for worked examples
using this template.

```markdown
# ADR-####: _[Short, decision-oriented title]_

**Status:** _[Proposed / Accepted / Superseded by ADR-####]_
**Date:** _[YYYY-MM-DD]_
**Deciders:** _[Council / ARB-lite / EA team]_

## Context

_[The situation that forced a decision. What was true, what was uncertain, what
constraint made the default/obvious choice insufficient.]_

## Decision

_[The decision, stated as a single clear sentence if possible.]_

## Consequences

_[What this makes easier, what this makes harder or forecloses, and what it costs to
reverse. Be honest about the trade-off — an ADR with no downside listed is a
marketing document, not a decision record.]_

## Related

_[Links to principles, guardrails, patterns, or other ADRs this decision depends on
or is depended on by.]_
```

## Why ADRs are immutable

Once accepted, an ADR is not edited to reflect new information — a new ADR is written
that supersedes it, with a link back. This preserves the actual history of *why* a
decision changed, which matters more in a multi-year transformation program than
having a single, always-current-looking document.
