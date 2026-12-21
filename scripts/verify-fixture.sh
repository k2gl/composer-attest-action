#!/usr/bin/env bash
set -euo pipefail

action_dir=$(cd "$(dirname "$0")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cd "$scratch"

export GITHUB_REPOSITORY=k2gl/phpunit-fluent-assertions
export GITHUB_REF=refs/tags/13.0.0
export GITHUB_SHA=12b76813621b35bd6275f115615bdc764c9a8718
artifact=phpunit-fluent-assertions-13.0.0.tar.gz
fixture="$artifact.sigstore.jsonl"

gh release download 13.0.0 --repo "$GITHUB_REPOSITORY" \
  --pattern "$artifact" --pattern "$fixture"
echo "4cd5fc1eec8b5e6ca65c22a773fad240b4672b9c3449de1271d9c5b1af3b5094  $artifact" | sha256sum --check

bash "$action_dir/scripts/portable-bundle.sh" "$artifact" "$fixture" > "$artifact.sigstore.json"
gh attestation verify "$artifact" --bundle "$artifact.sigstore.json" \
  --repo "$GITHUB_REPOSITORY" --source-ref "$GITHUB_REF" --source-digest "$GITHUB_SHA"

if GITHUB_SHA=0000000000000000000000000000000000000000 \
  bash "$action_dir/scripts/portable-bundle.sh" "$artifact" "$fixture"; then
  echo 'An attestation from a different commit must be rejected.' >&2
  exit 1
fi

if GITHUB_REF=refs/tags/0.0.0 \
  bash "$action_dir/scripts/portable-bundle.sh" "$artifact" "$fixture"; then
  echo 'An attestation from a different ref must be rejected.' >&2
  exit 1
fi

printf 'tampered\n' >> "$artifact"
if bash "$action_dir/scripts/portable-bundle.sh" "$artifact" "$fixture"; then
  echo 'A modified artifact must be rejected.' >&2
  exit 1
fi

echo 'Portable bundle checks passed.'
