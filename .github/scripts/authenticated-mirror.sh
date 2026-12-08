#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
set -euo pipefail
: "${MIRROR_KEY:?The enabled mirror requires its existing deploy key}"
if [[ "$CONFIGURED_NAMESPACE" != "$MIRROR_NAMESPACE" ]]; then
  echo "Mirror namespace has changed. Review the destination before pushing." >&2
  exit 1
fi
eval "$(ssh-agent -s)" >/dev/null
trap 'ssh-agent -k >/dev/null' EXIT
printf '%s\n' "$MIRROR_KEY" | tr -d '\r' | ssh-add - >/dev/null
unset MIRROR_KEY
export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o GlobalKnownHostsFile=/dev/null -o UserKnownHostsFile=$GITHUB_WORKSPACE/.github/scripts/mirror-known-hosts"
bash .github/scripts/mirror-fast-forward.sh "git@$MIRROR_HOST:$MIRROR_NAMESPACE/conflow.git"
