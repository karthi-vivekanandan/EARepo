# Guardrail G3 — Baseline policy set: encryption at rest/in transit, no public
# endpoints on data services, mandatory tags (app-id, owner, data-class, cost-center,
# environment).
#
# See: 03-standards-and-guardrails/guardrail-catalog-technology-cost.md (G3)
#
# Illustrative CI gate: evaluated against a Terraform plan summary. Expected input
# shape:
#
# {
#   "resources": [
#     {
#       "type": "data_service",
#       "address": "module.p5_database.azurerm_postgresql_flexible_server.main",
#       "public_network_access_enabled": false,
#       "encryption_at_rest": true,
#       "tags": {
#         "app-id": "APP-01234",
#         "owner": "division-architect@example.com",
#         "data-class": "internal",
#         "cost-center": "CC-4471",
#         "environment": "prod"
#       }
#     }
#   ]
# }

package guardrails.g3

import future.keywords.if
import future.keywords.in

required_tags := {"app-id", "owner", "data-class", "cost-center", "environment"}

default allow := false

allow if {
	count(deny_reasons) == 0
}

deny_reasons[msg] if {
	some resource in input.resources
	missing := required_tags - object.keys(resource.tags)
	count(missing) > 0
	msg := sprintf(
		"G3: %s is missing required tags: %v",
		[resource.address, missing],
	)
}

deny_reasons[msg] if {
	some resource in input.resources
	resource.type == "data_service"
	resource.public_network_access_enabled == true
	msg := sprintf(
		"G3: %s is a data service with a public endpoint enabled — not permitted",
		[resource.address],
	)
}

deny_reasons[msg] if {
	some resource in input.resources
	resource.type == "data_service"
	resource.encryption_at_rest == false
	msg := sprintf(
		"G3: %s does not have encryption at rest enabled",
		[resource.address],
	)
}
