# P9 — Vendor COTS, Cloud-Certified, No SaaS Edition → Vendor-Supported Replatform

**Disposition:** Rehost-adjacent (a justified, narrow exception to the no-rehost
stance) · **From:** Vendor product on-prem, no SaaS edition available · **To:**
Vendor-supported deployment on IaaS or managed middleware, at a contract or hardware
refresh event, using the vendor's own cloud deployment certification.

This pattern is explicitly named as an exception in the pattern catalog because it
looks like a rehost — and largely is one — but it's justified: the vendor's support
terms require it, not a shortcut around modernization effort.

## When to use this pattern

- Vendor certifies a specific cloud deployment topology (specific IaaS shapes,
  specific managed middleware versions) but does not offer or does not yet offer a
  SaaS edition.
- Vendor support would be voided or degraded by any deployment topology other than the
  certified one — this is the justification for treating it as an exception rather
  than defaulting to guardrail G13's rehost block.
- If the vendor has **no** viable cloud path at all, the correct disposition is Retain
  until contract expiry with a flag for product substitution — not this pattern.

## Implementation steps

### 1. Get the vendor's certified deployment topology in writing — don't infer it

```markdown
Certification checklist (this becomes the evidence attached to the G13 exception
request, not just an internal assumption):
- [ ] Vendor's official cloud deployment guide obtained and dated
- [ ] Specific supported VM shapes / managed middleware versions confirmed
- [ ] Vendor written confirmation that this topology maintains full support coverage
- [ ] Any deployment topology NOT covered (e.g., "not supported on Kubernetes") noted explicitly
```

### 2. File the guardrail G13 exception with the vendor certification as evidence

```markdown
# Using 05-templates/exception-request-template.md

## Exception Request: Vendor-forced IaaS deployment — [Product Name]

**What guardrail this deviates from:** G13 (no rehost without exception) — the
IaaS deployment resembles a rehost of the vendor's application tier.

**Why the standard path doesn't fit:** Vendor [name] does not certify [containerized /
managed-runtime] deployment; support coverage requires [specific VM configuration]
per vendor documentation dated [date], attached.

**Time-box:** Expiry aligned to the next vendor contract renewal or SaaS-edition
availability, whichever is sooner — not open-ended.

**Remediation plan:** Re-evaluate at contract renewal; if vendor has released a SaaS
edition or certified a managed-runtime deployment by then, re-disposition to P8 or a
standard replatform pattern.
```

### 3. Deploy on IaaS, but apply every guardrail that doesn't conflict with vendor certification

Being a rehost-adjacent exception for the *compute topology* doesn't exempt the
workload from guardrails that don't conflict with vendor support terms — tagging,
network isolation, and identity federation still apply.

```hcl
# Azure — VM deployment per vendor's certified topology, but still landing-zone-compliant
resource "azurerm_linux_virtual_machine" "vendor_app" {
  name                = "vm-vendorapp-01"
  resource_group_name = var.resource_group_name  # inside the landing zone — guardrail G1
  location            = var.location
  size                = "Standard_D4s_v5"        # per vendor's certified shape
  admin_username      = "azureuser"

  # Guardrail G5: no local password auth — key-based / Entra-integrated access only
  disable_password_authentication = true
  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/vendor-app-deploy.pub")
  }

  tags = {
    app-id      = "APP-11223"       # guardrail G3
    data-class  = "confidential"
    cost-center = "CC-4471"
    disposition = "rehost-exception-vendor-certified"
  }
}

resource "azurerm_managed_disk" "vendor_app_data" {
  name                 = "disk-vendorapp-data"
  resource_group_name  = var.resource_group_name
  location             = var.location
  storage_account_type = "Premium_LRS"
  create_option        = "Empty"
  disk_size_gb         = 512
  encryption_settings {
    enabled = true                  # guardrail G3: encryption at rest
  }
}
```

```hcl
# GCP equivalent
resource "google_compute_instance" "vendor_app" {
  name         = "vm-vendorapp-01"
  machine_type = "n2-standard-4"    # per vendor's certified shape
  zone         = "us-central1-a"

  boot_disk {
    initialize_params {
      image = "vendor-certified-image-family"
    }
  }

  shielded_instance_config {
    enable_secure_boot = true
  }

  labels = {
    app-id     = "app-11223"
    data-class = "confidential"
  }

  # Guardrail G5: no static keys — use a service account with workload identity federation
  service_account {
    email  = google_service_account.vendor_app.email
    scopes = ["cloud-platform"]
  }
}
```

### 4. Wrap the VM in the same automation discipline as any other workload — no manual console changes

```yaml
# Guardrail G2: infrastructure as code, no manual production changes.
# Even a vendor-certified VM deployment goes through the pipeline like everything else.
# .github/workflows/deploy-vendor-app.yml (excerpt)
- name: terraform plan
  run: terraform plan -out=tfplan
- name: OPA policy check (G3, G13 exception validity)
  run: opa eval --input tfplan.json --data 08-policy-as-code/opa/ "data.guardrails.g13.allow" --fail-defined
- name: terraform apply
  run: terraform apply tfplan
```

### 5. Set a calendar reminder tied to the exception expiry, not just a register entry

```markdown
The exception register entry alone doesn't prevent this from quietly becoming
permanent — pair it with an actual calendar trigger for whoever owns the vendor
relationship, timed to the contract renewal date named in the exception request.
```

## Guardrail checklist

- [ ] G13 — exception filed and approved, with vendor certification as evidence,
      expiry tied to contract renewal
- [ ] G1 — VM still deployed inside the landing zone, not a standalone subscription
- [ ] G2 — deployment is IaC and pipeline-driven, not a manual console build "because
      the vendor's install guide says to click through a wizard"
- [ ] G3 — tags, encryption at rest/in transit still apply
- [ ] G5 — no local/shared admin accounts, even though the OS is vendor-managed

## Common pitfalls

- **Treating this as "just like the old on-prem deployment, but in the cloud."** The
  guardrails that don't conflict with vendor certification (tagging, IaC, identity,
  encryption) still apply — this is a narrow exception to guardrail G13 specifically,
  not a blanket exemption from the whole catalog.
- **Filing the exception after the VM is already running.** File it as part of the
  disposition decision, with the vendor certification attached as evidence, before
  deployment — not retroactively when someone notices it during an audit.
- **No expiry trigger beyond the exception register.** See step 5 — a register entry
  nobody looks at is how "time-boxed" exceptions become permanent in practice.

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md)
- [`../../03-standards-and-guardrails/guardrail-catalog-technology-cost.md`](../../03-standards-and-guardrails/guardrail-catalog-technology-cost.md) — G13
- [`../../05-templates/exception-request-template.md`](../../05-templates/exception-request-template.md)
- [`p08-vendor-cots-saas-repurchase.md`](p08-vendor-cots-saas-repurchase.md) — re-evaluate against this pattern at every contract renewal
