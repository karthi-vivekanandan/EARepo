# P12 — New AI / Agentic Workloads → Build Cloud-Native on the Designated Platform

**Disposition:** New build · **From:** N/A (greenfield) or a point-solution AI tool
being brought under governance · **To:** Built on the designated AI platform (Vertex
AI as the GCP-native default; Azure AI Foundry / Azure OpenAI where data gravity is
Azure-placed), governed by the same guardrails plus model-risk management.

See [`../ai-and-agentic-workloads.md`](../ai-and-agentic-workloads.md) for the
platform position behind this pattern before implementing — this guide is the "how,"
that document is the "why" and the eligibility rules.

## When to use this pattern

- Any new production AI or agentic workload, regardless of how small the initial use
  case seems — "just a quick internal tool using an LLM" is exactly the kind of
  ungoverned adoption this pattern exists to prevent (see principle AP11 in
  [`../../01-principles/principles-register.md`](../../01-principles/principles-register.md)).
- Passes the standard eligibility screen plus the AI addendum (data grounding source,
  model risk tier, named accountable human) before any production traffic.

## Implementation steps

### 1. Route every model call through the model gateway — never call a provider API directly from application code

```python
# Anti-pattern: application code calling the model provider directly,
# with no usage policy, cost attribution, or prompt/response logging
# import openai
# response = openai.chat.completions.create(model="gpt-4", messages=[...])

# Correct: call the internal model gateway, which enforces policy and logs to the SIEM
import requests

def call_model_gateway(prompt: str, use_case_id: str) -> str:
    response = requests.post(
        "https://model-gateway.internal.example.com/v1/chat",
        headers={"Authorization": f"Bearer {get_service_token()}"},
        json={
            "use_case_id": use_case_id,   # ties usage back to the eligibility screen record
            "messages": [{"role": "user", "content": prompt}],
            "model_tier": "standard",
        },
    )
    response.raise_for_status()
    return response.json()["content"]
```

```hcl
# GCP — Vertex AI as the designated platform, accessed via a service with logging enabled
resource "google_vertex_ai_endpoint" "model_gateway" {
  name         = "model-gateway-endpoint"
  display_name = "Model Gateway"
  location     = "us-central1"
}

resource "google_logging_project_sink" "model_gateway_to_siem" {
  name        = "model-gateway-audit-sink"
  destination = "pubsub.googleapis.com/projects/${var.project_id}/topics/siem-ingest"
  filter      = "resource.type=\"aiplatform.googleapis.com/Endpoint\""
}
```

### 2. Grounding — retrieval against governed data products only, never direct database scraping

```python
# Anti-pattern: the agent queries the operational database directly for grounding
# cursor.execute("SELECT * FROM customer_accounts WHERE ...")   # NEVER do this

# Correct: retrieval against a published, governed data product (see P7's data
# product pattern) with its own access controls and lineage
def retrieve_context(query: str, use_case_id: str) -> list[str]:
    results = vector_search_client.search(
        index="governed-kb-customer-support",   # a declared data product, not a live OLTP table
        query=query,
        top_k=5,
    )
    return [r.chunk_text for r in results]
```

### 3. Agent orchestration — tool allowlists and human-in-the-loop for customer-impacting actions

```python
# Tool allowlist enforced in code, not left to the model's judgment
ALLOWED_TOOLS = {
    "lookup_order_status": lookup_order_status,
    "search_knowledge_base": retrieve_context,
    # Deliberately absent: any tool that writes/refunds/cancels without human approval
}

def execute_tool_call(tool_name: str, args: dict, use_case_id: str):
    if tool_name not in ALLOWED_TOOLS:
        raise PermissionError(f"Tool '{tool_name}' is not on the allowlist for {use_case_id}")
    return ALLOWED_TOOLS[tool_name](**args)

def execute_customer_impacting_action(action: str, args: dict, requester: str):
    # Human-in-the-loop gate — the agent proposes, a named human approves
    approval = request_human_approval(action=action, args=args, requester=requester)
    if not approval.approved:
        return {"status": "rejected", "reason": approval.reason}
    return perform_action(action, args)
```

### 4. Evaluation harness — run before and after deployment, not just once at launch

```python
# eval/regression_suite.py — run in CI before every model or prompt change ships
test_cases = load_eval_dataset("eval/customer_support_cases.jsonl")

def run_eval(model_version: str) -> dict:
    results = []
    for case in test_cases:
        response = call_model_gateway(case["prompt"], use_case_id="customer-support")
        score = judge_response(response, case["expected_criteria"])
        results.append(score)
    return {
        "model_version": model_version,
        "pass_rate": sum(r.passed for r in results) / len(results),
        "regressions": [r for r in results if not r.passed],
    }
```

```yaml
# CI gate — a prompt or model change that regresses the eval suite doesn't ship
# .github/workflows/deploy-agent.yml (excerpt)
- name: Run evaluation harness
  run: python eval/regression_suite.py --model-version ${{ github.sha }}
- name: Fail on regression
  run: |
    python -c "
    import json, sys
    r = json.load(open('eval-results.json'))
    sys.exit(1 if r['pass_rate'] < 0.95 else 0)
    "
```

### 5. Model risk inventory entry — required before production traffic, not paperwork done in parallel

```yaml
# model-risk-register/customer-support-agent.yaml
use_case_id: customer-support-agent-v1
model_risk_tier: 2                       # per SR 11-7-style tiering, proportional to materiality
data_grounding_source: governed-kb-customer-support   # a declared data product, see step 2
accountable_human: jane.doe@example.com  # named individual, not a team alias
eligibility_screen_ref: SCREEN-2026-0089
ai_addendum_completed: true
```

### 6. Wire the AI addendum into the standard eligibility screen — don't run a separate process

```markdown
Using 05-templates/cloud-eligibility-screen.md, plus the AI addendum:
- [ ] Data grounding source declared and is a governed data product (step 2)
- [ ] Model risk tier assigned (step 5)
- [ ] Named human accountable for the agent's actions (step 5)
- [ ] Evaluation harness passing threshold met (step 4)
- [ ] All model calls route through the model gateway (step 1) — no direct provider SDK calls in application code
```

## Guardrail checklist

- [ ] AP11 — no production AI workload calls a model provider directly; everything
      routes through the model gateway
- [ ] R2/AP10 — grounding data is a governed data product, never a live database query
- [ ] G5 — service identity used for the gateway and any tool integrations, not static
      API keys committed to a repo
- [ ] G11 — prompt/response logging reaches the central SIEM, same as every other
      workload's observability requirement
- [ ] Eligibility screen + AI addendum on file before production traffic

## Common pitfalls

- **A developer wiring up a provider SDK directly "just for a prototype," and the
  prototype quietly reaching production.** Enforce the model-gateway-only rule in code
  review and in CI (e.g., a lint rule blocking direct provider SDK imports in
  production code paths), not just in a policy document.
- **Grounding an agent on a live copy of an operational database** because it's the
  fastest way to get a demo working — this is the AI-specific version of the
  ad-hoc-database-link anti-pattern (see
  [`../../03-standards-and-guardrails/anti-patterns.md`](../../03-standards-and-guardrails/anti-patterns.md))
  and needs to be caught before it becomes the production grounding source.
- **No human-in-the-loop gate on a "low-risk" action that turns out to be
  customer-impacting** (e.g., an agent that can auto-send a customer communication).
  Any action visible to a customer or affecting an account should default to requiring
  approval until proven safe to automate, not the other way around.
- **Treating the evaluation harness as a launch-day checkbox** instead of a standing CI
  gate — model and prompt changes after launch need the same regression check as the
  initial release.

## Related

- [`../ai-and-agentic-workloads.md`](../ai-and-agentic-workloads.md) — the platform
  position and eligibility rules behind this pattern
- [`../../05-templates/cloud-eligibility-screen.md`](../../05-templates/cloud-eligibility-screen.md)
- [`../../01-principles/principles-register.md`](../../01-principles/principles-register.md) — principle AP11
