#!/bin/bash

cd -- "$(dirname -- "${BASH_SOURCE[0]}")" || exit
source ./scripts/runner.sh || exit

install_validate_hostname
if [[ -d ./migrations/$HOSTNAME ]]; then
  find "./migrations/$HOSTNAME" -mindepth 1 ! -type d -print0 |
    while IFS= read -r -d '' entry; do
      install_validate_link "$HOSTNAME" "$entry"
    done
fi

install_run --pending
