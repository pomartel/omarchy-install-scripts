#!/bin/bash
# Shared execution and reporting for bootstrap and pending migrations.
# shellcheck disable=SC1090,SC2034,SC2329

set -Eeuo pipefail
shopt -s nullglob
trap 'printf "Setup failed at %s:%s\n" "${BASH_SOURCE[0]}" "$LINENO" >&2' ERR

# shellcheck source=scripts/paths.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/paths.sh"

# Called by a fragment whose external prerequisite is not ready yet, followed by
# `return`. Bootstrap continues and reports it; pending migrations stop and keep
# its link. A nonzero return would end the run because fragments are sourced.
install_defer() {
  printf 'Deferred: %s\n' "$*" >&2
  install_deferral=1
}

install_validate_hostname() {
  if [[ $HOSTNAME != lenovo && $HOSTNAME != asus ]]; then
    printf "ERROR: Unsupported hostname '%s'. Expected lenovo or asus.\n" "$HOSTNAME" >&2
    return 1
  fi
}

install_validate_link() {
  local link=$1 source_path install_scope destination
  source_path=${link#./migrations/"$HOSTNAME"/}
  if ! install_parse_script_path "$source_path"; then
    printf 'Invalid migration path: %s\n' "$link" >&2
    return 1
  fi
  if [[ $install_scope != common && $install_scope != "$HOSTNAME" ]]; then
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

install_commit_migrations() {
  local repo=$1 path
  local -a tracked=()
  for path in "${install_removed[@]}"; do
    if git -C "$repo" ls-files --error-unmatch -- "$path" >/dev/null 2>&1; then
      tracked+=("$path")
    fi
  done
  ((${#tracked[@]} > 0)) || return 0

  # Commit only this run's removed links, leaving unrelated staged changes alone.
  git -C "$repo" commit --only \
    -m "Record completed migrations on $HOSTNAME" -- "${tracked[@]}" || return
  git -C "$repo" push || return
}

install_report_scripts() {
  local end=$1 index duration result
  ((${#install_ran[@]} > 0)) || return 0

  printf '\nScripts run:\n'
  for index in "${!install_ran[@]}"; do
    duration=$(awk -v start="${install_run_starts[$index]}" \
      -v end="${install_run_ends[$index]:-$end}" 'BEGIN { printf "%.2f", end - start }')
    result=${install_run_results[$index]:-not completed}
    printf '  %ss  [%s] %s\n' "$duration" "$result" "${install_ran[$index]}"
  done
  printf '\n'
}

install_run() {
  local mode=$1 root=. script index
  install_mode=$mode
  case $mode in
  --pending) root=./migrations/$HOSTNAME ;;
  --all) ;;
  *)
    printf 'Invalid execution mode: %s (expected --all or --pending).\n' "$mode" >&2
    return 1
    ;;
  esac

  local -a install_scripts=(
    "$root/packages/common/"*.sh
    "$root/packages/$HOSTNAME/"*.sh
    "$root/configs/common/"*.sh
    "$root/configs/$HOSTNAME/"*.sh
  )

  for script in "${install_scripts[@]}"; do
    index=${#install_ran[@]}
    install_ran+=("${script#"$root/"}")
    install_run_starts+=("$EPOCHREALTIME")
    source "$script"
    install_run_ends[index]=$EPOCHREALTIME
    if [[ -n $install_deferral ]]; then
      install_deferral=
      install_run_results[index]=deferred
      install_deferred+=("${script#"$root/"}")
      # Later migrations may depend on this one; keep them all for retry.
      [[ $mode == --all ]] || break
      continue
    fi
    install_run_results[index]=completed
    install_completed=$((install_completed + 1))
    if [[ $mode == --pending ]]; then
      rm -- "$script"
      install_removed+=("$script")
    fi
  done
}

install_start_time=$EPOCHREALTIME
install_repo=$PWD
install_removed=()
install_ran=()
install_run_starts=()
install_run_ends=()
install_run_results=()
install_completed=0
install_mode=
install_deferral=
install_deferred=()

# These variables are assigned inside the trap before they are used.
# shellcheck disable=SC2154
trap '
  status=$?
  install_end_time=$EPOCHREALTIME
  if ! install_commit_migrations "$install_repo"; then
    printf "Could not commit or push completed migrations; check Git and retry manually.\n" >&2
    if ((status == 0)); then
      status=1
    fi
  fi
  if ((${#install_deferred[@]} > 0 && status == 0)); then
    status=1
  fi
  elapsed=$(awk -v start="$install_start_time" -v end="$EPOCHREALTIME" "BEGIN { printf \"%.1f\", end - start }")
  if ((status != 0)); then
    exec >&2
  fi
  install_report_scripts "$install_end_time"
  if ((status != 0)); then
    printf "Installation failed: "
  fi
  printf "%s scripts completed successfully in %ss.\n" "$install_completed" "$elapsed"
  if ((${#install_deferred[@]} > 0)); then
    if [[ $install_mode == --pending ]]; then
      printf "Deferred migrations remain pending; rerun ./apply-migrations.sh once ready.\n"
    else
      printf "\nDeferred until their prerequisites are ready; queue them, then run ./apply-migrations.sh:\n"
      for script in "${install_deferred[@]}"; do
        printf "  ./queue-migration.sh %s %s\n" "$script" "$HOSTNAME"
      done
    fi
  fi
  exit "$status"
' EXIT
