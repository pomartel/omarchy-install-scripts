# install: once
# qs-yadm was renamed pomartel.yadm (repository pomartel/omarchy-yadm), which
# install-plugins.sh adds. Remove the old checkout unless it holds local work;
# the new plugin moves its state directory on its first run.
old_plugin=~/.config/omarchy/plugins/qs-yadm
if [[ -d $old_plugin ]]; then
  git -C "$old_plugin" fetch --quiet || return
  if [[ -n $(git -C "$old_plugin" status --porcelain) ||
  -n $(git -C "$old_plugin" log --oneline '@{upstream}..') ]]; then
    echo "$old_plugin has unpublished changes; move them to pomartel.yadm first." >&2
    unset old_plugin
    return 1
  fi
  omarchy-plugin-remove qs-yadm --yes || return
fi
unset old_plugin
