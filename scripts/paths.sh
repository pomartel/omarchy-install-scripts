#!/bin/bash
# Shared script path rules for queueing and applying migrations.

# Accept only a .sh file directly inside packages/ or configs/{common,lenovo,asus}/
# and set install_scope to its directory for the caller.
# shellcheck disable=SC2034
install_parse_script_path() {
  [[ $1 =~ ^(packages|configs)/(common|lenovo|asus)/([^./][^/]*\.sh)$ ]] || return
  install_scope=${BASH_REMATCH[2]}
}
