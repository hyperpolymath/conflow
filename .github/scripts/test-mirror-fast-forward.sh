#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
set -euo pipefail

mirror_script=$(cd "$(dirname "$0")" && pwd)/mirror-fast-forward.sh
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
git init --quiet --bare --initial-branch=main "$fixture/destination.git"
git init --quiet --initial-branch=main "$fixture/source"
cd "$fixture/source"
git config user.name 'Mirror fixture'
git config user.email 'mirror@example.invalid'
git config commit.gpgsign false
git commit --quiet --allow-empty -m base
remote="$fixture/destination.git"
if bash "$mirror_script" "$remote"; then
  echo 'A missing destination branch must never be created.' >&2
  exit 1
fi
git push --quiet "$remote" HEAD:refs/heads/main
git commit --quiet --allow-empty -m next
bash "$mirror_script" "$remote"
[[ "$(git --git-dir="$remote" rev-parse main)" == "$(git rev-parse HEAD)" ]]
bash "$mirror_script" "$remote"
git switch --quiet -c independent HEAD~1
git commit --quiet --allow-empty -m independent
before=$(git --git-dir="$remote" rev-parse main)
if bash "$mirror_script" "$remote"; then
  echo 'Divergent history must never be replaced.' >&2
  exit 1
fi
[[ "$(git --git-dir="$remote" rev-parse main)" == "$before" ]]
