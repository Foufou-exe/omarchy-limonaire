#!/usr/bin/env bash
# Local check: run it before sharing a change.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
omarchy plugin validate "$PWD"
node --test tests/*.test.js
