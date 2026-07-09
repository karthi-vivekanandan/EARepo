# Guardrail G13 — No rehost without an approved exception.
#
# See: 03-standards-and-guardrails/guardrail-catalog-technology-cost.md (G13)
#      03-standards-and-guardrails/disposition-framework.md (rehost rule)
#
# Illustrative CI gate: evaluated against a pipeline input document assembled from
# the disposition register plus the deployment request. Expected input shape:
#
# {
#   "disposition": {
#     "application_id": "APP-01234",
#     "disposition": "rehost",
#     "exception": {
#       "approved_by": "ARB-LITE-2026-014",
#       "hard_exit_event": false,
#       "evidenced_tco_reduction_pct": 24,
#       "modernization_commitment": {
#         "target_disposition": "replatform",
#         "committed_by": "2027-06-30"
#       }
#     }
#   }
# }

package guardrails.g13

import future.keywords.if
import future.keywords.in

default allow := false

# A non-rehost disposition is never subject to this guardrail.
allow if {
	input.disposition.disposition != "rehost"
}

# A rehost is allowed only when an exception exists AND it meets the bar.
allow if {
	input.disposition.disposition == "rehost"
	exception_is_justified
	modernization_commitment_is_funded_and_timeboxed
}

exception_is_justified if {
	input.disposition.exception.approved_by != ""
	input.disposition.exception.hard_exit_event == true
}

exception_is_justified if {
	input.disposition.exception.approved_by != ""
	input.disposition.exception.evidenced_tco_reduction_pct >= 20
}

modernization_commitment_is_funded_and_timeboxed if {
	commitment := input.disposition.exception.modernization_commitment
	commitment.target_disposition in {"replatform", "retire", "consolidate", "repurchase"}
	commitment.committed_by != ""
}

# Human-readable denial reasons for the pipeline log.
deny_reasons[msg] if {
	input.disposition.disposition == "rehost"
	not exception_is_justified
	msg := sprintf(
		"G13: application %s is dispositioned 'rehost' with no approved exception (hard exit event or >=20%% evidenced TCO reduction required)",
		[input.disposition.application_id],
	)
}

deny_reasons[msg] if {
	input.disposition.disposition == "rehost"
	exception_is_justified
	not modernization_commitment_is_funded_and_timeboxed
	msg := sprintf(
		"G13: application %s has an approved rehost exception but no funded modernization commitment on file",
		[input.disposition.application_id],
	)
}
