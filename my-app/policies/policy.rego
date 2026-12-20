# METADATA
# title: Source repository label
# description: Images must name the omarnader456 repository they were built from.
# custom:
#   name: source-label
#   result_type: generic
#   weight: 10
#   not_compliant_title: Missing source repository label
#   details_order:
#     - label
#     - reason

package docker.scout

import rego.v1

default pass := false

pass if {
    count(violation) == 0
}

source := object.get(
    input,
    ["source", "image", "config", "config", "Labels", "org.opencontainers.image.source"],
    ""
)

violation contains v if {
    not startswith(source, "https://github.com/omarnader456/")

    v := {
        "message": "Image does not name an omarnader456 GitHub repository as its source",
        "detail": {
            "label": "org.opencontainers.image.source",
            "reason": "Missing or not a github.com/omarnader456 repository"
        },
        "remediation": "Add LABEL org.opencontainers.image.source=\"https://github.com/omarnader456/DockerStudy/tree/main/my-app\" to the final Dockerfile stage"
    }
}
