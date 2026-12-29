#!/usr/bin/env bash
# Local check: run it before sharing a change.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
# The manifest can only be checked where Omarchy is: not on GitHub's runners.
if command -v omarchy >/dev/null; then
  omarchy plugin validate "$PWD"
else
  echo "omarchy not found: the manifest is not validated" >&2
fi
node --test tests/*.test.js
