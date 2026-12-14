#!/bin/bash

set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
# Run scripts/check.sh before each commit made in this clone.
git config core.hooksPath .githooks
git pull --ff-only
./apply-migrations.sh

for extension in browser-tab-focus icloud-reminders-keyboard-shortcuts; do
  path="$HOME/.local/share/$extension"
  [[ -e $path/.git ]] || continue
  before=$(git -C "$path" rev-parse HEAD)
  git -C "$path" pull --ff-only
  if [[ $(git -C "$path" rev-parse HEAD) != "$before" ]]; then
    printf 'Rechargez %s dans brave://extensions puis actualisez les onglets concernés.\n' "$extension"
  fi
done
