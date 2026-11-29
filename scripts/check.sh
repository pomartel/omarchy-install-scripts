#!/bin/bash

set -euo pipefail
shopt -s nullglob

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
scripts=(*.sh .githooks/pre-commit scripts/*.sh packages/*/*.sh configs/*/*.sh)

for script in "${scripts[@]}"; do
  bash -n "$script"
done
shellcheck -s bash "${scripts[@]}"
shfmt -d "${scripts[@]}"

# Validate queued links for both laptops without following them into execution.
source scripts/paths.sh
for laptop in lenovo asus; do
  [[ -d migrations/$laptop ]] || continue
  while IFS= read -r -d '' entry; do
    install_validate_link "$laptop" "$entry"
  done < <(find "./migrations/$laptop" -mindepth 1 ! -type d -print0)
done

# Parse the CUPS filter without writing bytecode.
python3 -c 'import ast, sys; ast.parse(open(sys.argv[1]).read(), sys.argv[1])' \
  configs/lenovo/maison-pdf-normalize
git diff --check
git diff --cached --check

printf 'Static checks passed for %s shell scripts.\n' "${#scripts[@]}"
