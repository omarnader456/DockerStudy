package docker

test_local_context_allowed if {
  decision.allow with input as {"local": {"name": "."}}
}

test_pinned_dhi_image_allowed if {
  decision.allow with input as {"image": {
    "ref": "dhi.io/node:22-alpine3.23@sha256:920a7460ab7ac19ce6a9a38fb23b244bcfed1cf78705f7fe117195c58b307f4d",
    "host": "dhi.io",
    "fullRepo": "dhi.io/node",
    "isCanonical": true,
  }}
}

test_unpinned_dhi_image_denied if {
  result := decision with input as {"image": {
    "ref": "dhi.io/node:22-alpine3.23",
    "host": "dhi.io",
    "fullRepo": "dhi.io/node",
    "isCanonical": false,
  }}
  not result.allow
  "image dhi.io/node:22-alpine3.23 must be pinned by digest (@sha256:...)" in result.deny_msg
}

test_docker_hub_image_denied if {
  not decision.allow with input as {"image": {
    "ref": "docker.io/library/node:22",
    "host": "docker.io",
    "fullRepo": "docker.io/library/node",
    "isCanonical": false,
  }}
}
