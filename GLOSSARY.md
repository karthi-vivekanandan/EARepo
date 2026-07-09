# Glossary

Acronyms and terms used throughout this repository.

| Term | Meaning |
|---|---|
| **7R** | The seven application dispositions used in this framework: Retire, Consolidate, Repurchase, Refactor/Re-architect, Replatform, Retain, Rehost. See [`03-standards-and-guardrails/disposition-framework.md`](03-standards-and-guardrails/disposition-framework.md). |
| **ADR** | Architecture Decision Record — a short, immutable record of a significant architectural decision, its context, and its consequences. See [`06-decision-records/`](06-decision-records/README.md). |
| **ARB-lite** | Architecture Review Board, lightweight variant — a weekly, 45-minute, exception-only review body. Standard-pattern migrations never reach it. See [`00-governance/operating-model.md`](00-governance/operating-model.md). |
| **BIAN** | Banking Industry Architecture Network — an industry reference model for banking business capabilities, used here as the capability taxonomy for rationalization. See [`02-reference-models/bian-capability-model.md`](02-reference-models/bian-capability-model.md). |
| **BYOL** | Bring Your Own License — reusing an existing on-premises software license in the cloud. |
| **CMDB** | Configuration Management Database — the system of record for application and infrastructure inventory. |
| **DR** | Disaster Recovery. |
| **FFIEC** | Federal Financial Institutions Examination Council — issues the US IT examination handbooks that frame how cloud outsourcing is examined. |
| **FinOps** | The discipline of managing cloud financial accountability (budgets, showback/chargeback, rightsizing) as an operational practice. |
| **GLBA** | Gramm-Leach-Bliley Act — US federal law; its Safeguards Rule governs protection of non-public personal information (NPI). |
| **G-SIB** | Global Systemically Important Bank — a heightened-standards regulatory tier; see [`03-standards-and-guardrails/guardrail-catalog-regulatory-risk.md`](03-standards-and-guardrails/guardrail-catalog-regulatory-risk.md). |
| **ICFR** | Internal Control over Financial Reporting — the SOX-relevant control scope. |
| **KYC** | Know Your Customer. |
| **NPI** | Non-Public (Personal) Information — the data class protected under GLBA. |
| **OPA** | Open Policy Agent — a general-purpose policy engine, used here to illustrate guardrail enforcement as code (Rego rules). See [`08-policy-as-code/`](08-policy-as-code/README.md). |
| **RACI** | Responsible, Accountable, Consulted, Informed — a decision-rights model. See [`00-governance/decision-rights-raci.md`](00-governance/decision-rights-raci.md). |
| **RTO / RPO** | Recovery Time Objective / Recovery Point Objective — resilience targets per application tier. |
| **SIEM / SOAR** | Security Information and Event Management / Security Orchestration, Automation and Response. |
| **SOX** | Sarbanes-Oxley Act — governs financial reporting controls; migrations touching ICFR-scoped systems are SOX-relevant changes. |
| **TCO** | Total Cost of Ownership — infrastructure + licenses + operations + migration amortization, the measure this framework insists on (never infrastructure spend alone). |
| **TIME** | Tolerate, Invest, Migrate, Eliminate — the Stage-1 bulk-triage classification, prior to full disposition scoring. |
| **TOGAF** | The Open Group Architecture Framework — the EA methodology whose artifact categories (principles, standards, patterns, templates, ADRs) structure this repository. |
| **TPRM** | Third-Party Risk Management. |
