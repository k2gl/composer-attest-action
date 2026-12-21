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
contents=$(tar -xOf "$archive" example-v1.2.3-rc.1+build/README.md)
test "$contents" = 'published artifact'
members=$(tar -tzf "$archive")
if grep -Fq 'untracked.txt' <<< "$members"; then
  echo 'Untracked files must not be included.' >&2
  exit 1
fi

# The literal shell substitution is hostile input, not an expression to run.
# shellcheck disable=SC2016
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
env_lines=$(wc -l < "$GITHUB_ENV")
test "$env_lines" -eq 1
echo 'Archive checks passed.'
