# install: once
# The pomartel.keyboard-backlight shell service (tracked by YADM) now runs the
# keyboard backlight schedule, so the old keyboard-backlight plugin goes.
plugins=$(omarchy-plugin-list --json) || return
if jq -e 'any(.[]; .id == "keyboard-backlight")' <<<"$plugins" >/dev/null; then
  omarchy-plugin-remove keyboard-backlight --yes || return
fi
unset plugins
