# 08 — Policy as Code (Illustrative)

Everything in [`03-standards-and-guardrails/`](../03-standards-and-guardrails/README.md)
states an enforcement mechanism. This folder shows what "enforcement mechanism" looks
like as actual code for a couple of guardrails and one migration pattern — proof that
the guardrail catalog isn't just documentation, plus a concrete reference for anyone
implementing it.

These are **illustrative reference snippets**, not a production policy library. They
show the shape and intent of the enforcement; a real implementation would be tailored
to the organization's actual pipeline, cloud policy engine, and Terraform module
conventions.

## Contents

| File | Guardrail / pattern it illustrates |
|---|---|
| [`opa/g13-no-rehost-without-exception.rego`](opa/g13-no-rehost-without-exception.rego) | **G13** — blocks a rehost disposition in CI unless an approved, time-boxed exception with a funded modernization commitment exists |
| [`opa/g3-baseline-tagging-and-encryption.rego`](opa/g3-baseline-tagging-and-encryption.rego) | **G3** — baseline policy set: mandatory tags, no public endpoints on data services |
| [`terraform-stubs/pattern-p1-java-appserver-replatform/`](terraform-stubs/pattern-p1-java-appserver-replatform/) | **P1** — Java-on-app-server replatform: containerized app on managed Kubernetes + managed database, illustrating the pattern catalog entry as infrastructure code |

## How these snippets are meant to be read

Each Rego policy is written against a small, explicit input document (shown in a
comment at the top of the file) that mirrors what a disposition-record lookup plus a
Terraform plan summary would produce in a real pipeline. The Terraform stub is a
minimal, syntactically valid module skeleton — it does not deploy anything on its own
and has no backend or provider credentials configured.
