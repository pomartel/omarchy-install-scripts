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

# A script marked `# install: once` only moves existing laptops to a new state:
# bootstrap skips it, and the run that consumes its last queued link deletes it.
install_is_once() {
  grep -Fqx '# install: once' -- "$1"
}

install_retire_once() {
  local source_path=$1 laptop
  install_is_once "$source_path" || return 0
  for laptop in lenovo asus; do
    [[ ! -L ./migrations/$laptop/$source_path ]] || return 0
  done
  rm -- "$source_path"
  install_removed+=("$source_path")
  printf 'Removed one-time script %s; no laptop still queues it.\n' "$source_path"
}

# Git can clone into an empty directory and refuses nonempty destinations.
# Accept an existing checkout only when it belongs to the requested project.
install_clone() {
  local url=$1 path=$2
  if [[ -e $path/.git ]]; then
    if [[ $(git -C "$path" remote get-url origin) != "$url" ]]; then
      printf 'Unexpected Git origin in %s. Check the checkout before retrying.\n' "$path" >&2
      return 1
    fi
    git -C "$path" rev-parse --verify HEAD >/dev/null
  elif [[ -L $path ]]; then
    printf 'Refusing to clone through symlink: %s\n' "$path" >&2
    return 1
  else
    git clone "$url" "$path"
  fi
}

install_validate_hostname() {
  if [[ $HOSTNAME != lenovo && $HOSTNAME != asus ]]; then
    printf "ERROR: Unsupported hostname '%s'. Expected lenovo or asus.\n" "$HOSTNAME" >&2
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
  # --no-verify: removing links must not depend on the static-check tools.
  git -C "$repo" commit --only --no-verify \
    -m "Record completed migrations on $HOSTNAME" -- "${tracked[@]}" || return
  git -C "$repo" push || return
}

# Print END - START, two EPOCHREALTIME values, in seconds with DIGITS decimals.
# Integer microseconds avoid an awk per script and any locale decimal separator.
install_seconds() {
  local micros=$((${2/[.,]/} - ${1/[.,]/})) digits=$3
  printf '%d.%0*d' $((micros / 1000000)) "$digits" $((micros % 1000000 / 10 ** (6 - digits)))
}

install_report_scripts() {
  local end=$1 index duration result
  ((${#install_ran[@]} > 0)) || return 0

  printf '\nScripts run:\n'
  for index in "${!install_ran[@]}"; do
    duration=$(install_seconds "${install_run_starts[$index]}" "${install_run_ends[$index]:-$end}" 2)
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

  # Locale-aware sorting can ignore leading underscores. Expand prerequisites first.
  local -a install_scripts=(
    "$root/packages/common/"{_,[!_]}*.sh
    "$root/packages/$HOSTNAME/"{_,[!_]}*.sh
    "$root/configs/common/"{_,[!_]}*.sh
    "$root/configs/$HOSTNAME/"{_,[!_]}*.sh
  )

  for script in "${install_scripts[@]}"; do
    if [[ $mode == --all ]] && install_is_once "$script"; then
      continue
    fi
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
    if [[ $mode == --pending ]]; then
      rm -- "$script"
      install_removed+=("$script")
      # Git does not track the emptied scope and group directories.
      rmdir --ignore-fail-on-non-empty -- "${script%/*}" "${script%/*/*}"
      install_retire_once "${script#"$root/"}"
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
  elapsed=$(install_seconds "$install_start_time" "$EPOCHREALTIME" 1)
  if ((status != 0)); then
    exec >&2
  fi
  install_report_scripts "$install_end_time"
  if ((status != 0)); then
    printf "Installation failed: "
  fi
  # Every finished script is either completed or deferred.
  printf "%s scripts completed successfully in %ss.\n" \
    "$((${#install_run_ends[@]} - ${#install_deferred[@]}))" "$elapsed"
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
