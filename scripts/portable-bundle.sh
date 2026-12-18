#!/usr/bin/env bash
set -euo pipefail

gh attestation verify "$1" \
  --bundle "$2" \
  --repo "$GITHUB_REPOSITORY" \
  --source-ref "$GITHUB_REF" \
  --source-digest "$GITHUB_SHA" \
  --format json | jq -ce '.[0].attestation.bundle | select(.mediaType and .verificationMaterial and .dsseEnvelope)'
