#!/usr/bin/env bash
set -euo pipefail

package_name=$1
release_tag=$2
commit=$3

# These values form a single portable artifact filename and a tar member prefix.
# In particular, reject path separators, shell syntax and release asset labels.
if [[ ! "$package_name" =~ ^[A-Za-z0-9._+][A-Za-z0-9._+-]*$ ]]; then
  echo 'package-name must be a filename component (letters, digits, dot, underscore, plus or hyphen).' >&2
  exit 1
fi

if [[ ! "$release_tag" =~ ^[A-Za-z0-9._+][A-Za-z0-9._+-]*$ ]]; then
  echo 'tag must be a filename component (letters, digits, dot, underscore, plus or hyphen).' >&2
  exit 1
fi

tarball="$package_name-$release_tag.tar.gz"
git archive --format=tar.gz \
  --prefix="$package_name-$release_tag/" \
  --output="$tarball" "$commit"

printf 'ACA_TARBALL=%s\n' "$tarball" >> "$GITHUB_ENV"
