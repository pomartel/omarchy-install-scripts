#!/bin/bash
# Shared script path rules for queueing and applying migrations.

# Accept only a .sh file directly inside packages/ or configs/{common,lenovo,asus}/
# and set install_scope to its directory for the caller.
# shellcheck disable=SC2034
install_parse_script_path() {
  [[ $1 =~ ^(packages|configs)/(common|lenovo|asus)/([^./][^/]*\.sh)$ ]] || return
  install_scope=${BASH_REMATCH[2]}
}

# Validate one queued entry of ./migrations/LAPTOP from the repository root.
install_validate_link() {
  local laptop=$1 link=$2 source_path install_scope destination
  source_path=${link#./migrations/"$laptop"/}
  if ! install_parse_script_path "$source_path"; then
    printf 'Invalid migration path: %s\n' "$link" >&2
    return 1
  fi
  if [[ $install_scope != common && $install_scope != "$laptop" ]]; then
    printf 'Invalid migration target: %s\n' "$link" >&2
    return 1
  fi
  if [[ ! -L $link || ! -f $link ]]; then
    printf 'Invalid or broken migration link: %s\n' "$link" >&2
    return 1
  fi
  destination=$(readlink -- "$link")
  if [[ $destination == /* ]] || [[ $(realpath -e -- "$link") != "$PWD/$source_path" ]]; then
    printf 'Migration must be a relative link to %s: %s\n' "$source_path" "$link" >&2
    return 1
  fi
}
