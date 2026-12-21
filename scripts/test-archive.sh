#!/usr/bin/env bash
set -euo pipefail

action_dir=$(cd "$(dirname "$0")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cd "$scratch"

git init --quiet
git config user.name 'Archive fixture'
git config user.email 'fixture@example.invalid'
printf 'published artifact\n' > README.md
printf 'untracked data\n' > untracked.txt
git add README.md
git commit --quiet -m 'Archive fixture'
commit=$(git rev-parse HEAD)

export GITHUB_ENV="$scratch/github-env"
bash "$action_dir/scripts/build-archive.sh" example v1.2.3-rc.1+build "$commit"

archive=example-v1.2.3-rc.1+build.tar.gz
grep -Fxq "ACA_TARBALL=$archive" "$GITHUB_ENV"
test "$(tar -xOf "$archive" example-v1.2.3-rc.1+build/README.md)" = 'published artifact'
if tar -tzf "$archive" | grep -Fq 'untracked.txt'; then
  echo 'Untracked files must not be included.' >&2
  exit 1
fi

for invalid in '../other' '-flag' 'name#label' '$(touch injected)' $'name\nINJECTED=true'; do
  if bash "$action_dir/scripts/build-archive.sh" "$invalid" v1.2.3 "$commit"; then
    echo 'An unsafe package name was accepted.' >&2
    exit 1
  fi

  if bash "$action_dir/scripts/build-archive.sh" example "$invalid" "$commit"; then
    echo 'An unsafe tag was accepted.' >&2
    exit 1
  fi
done

test ! -e injected
test "$(wc -l < "$GITHUB_ENV")" -eq 1
echo 'Archive checks passed.'
