package docker

default allow := false

# The build context, including the Dockerfile itself
allow if input.local

# Docker's own build tooling: the Dockerfile frontend named by
# "# syntax=", and the SBOM scanner that --sbom=true runs
allow if {
  input.image.fullRepo in {
    "docker.io/docker/dockerfile",
    "docker.io/docker/buildkit-syft-scanner",
  }
}

# Base images: Docker Hardened Images, pinned by digest
allow if {
  input.image.host == "dhi.io"
  input.image.isCanonical
}

deny_msg contains msg if {
  not allow
  input.image
  input.image.host != "dhi.io"
  msg := sprintf("image %s is not from dhi.io; base images must be Docker Hardened Images", [input.image.ref])
}

deny_msg contains msg if {
  not allow
  input.image.host == "dhi.io"
  not input.image.isCanonical
  msg := sprintf("image %s must be pinned by digest (@sha256:...)", [input.image.ref])
}

decision := {"allow": allow, "deny_msg": deny_msg}
