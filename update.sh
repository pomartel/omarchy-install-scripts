#!/bin/bash

set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
# Run scripts/check.sh before each commit made in this clone.
git config core.hooksPath .githooks
git pull --ff-only
exec ./apply-migrations.sh
