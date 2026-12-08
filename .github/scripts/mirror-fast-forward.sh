#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
set -euo pipefail

remote=${1:?existing mirror URL required}
target=$(git rev-parse --verify 'HEAD^{commit}')
branch=refs/heads/main
git fetch --quiet --no-tags "$remote" "$branch"
previous=$(git rev-parse --verify 'FETCH_HEAD^{commit}')
if ! git merge-base --is-ancestor "$previous" "$target"; then
  echo "Mirror main ($previous) is not an ancestor of $target. Leaving it untouched." >&2
  exit 1
fi

# The ancestry check permits only a fast-forward. The exact lease also rejects
# a deletion or concurrent update between the fetch and push.
git push --force-with-lease="$branch:$previous" "$remote" "$target:$branch"
