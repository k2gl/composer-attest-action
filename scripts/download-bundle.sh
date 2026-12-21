#!/usr/bin/env bash
set -euo pipefail

artifact=$1
action_dir=$(cd "$(dirname "$0")/.." && pwd)

gh attestation download "$artifact" --repo "$GITHUB_REPOSITORY"
digest=$(sha256sum "$artifact")
digest=${digest%% *}
mv "sha256:$digest.jsonl" "$artifact.sigstore.jsonl"

portable=$(mktemp "$artifact.sigstore.json.XXXXXX")
trap 'rm -f "$portable"' EXIT
bash "$action_dir/scripts/portable-bundle.sh" "$artifact" "$artifact.sigstore.jsonl" > "$portable"
mv "$portable" "$artifact.sigstore.json"
