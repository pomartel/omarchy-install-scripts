# install: once
# Keep local plugin work intact. Omarchy updates a clean checkout by fast-forward.
yadm_plugin_dir="$HOME/.config/omarchy/plugins/pomartel.yadm"
if [[ ! -d $yadm_plugin_dir/.git ]]; then
  install_defer 'Waiting for the pomartel.yadm plugin checkout.'
  return
fi
yadm_plugin_changes=$(git -C "$yadm_plugin_dir" status --porcelain) || return
if [[ -n $yadm_plugin_changes ]]; then
  install_defer 'Waiting for a clean pomartel.yadm checkout.'
  return
fi
if omarchy-hyprland-session-locked || [[ $? != 1 ]]; then
  install_defer 'The shell can restart once the desktop is unlocked.'
  return
fi
omarchy-plugin-update pomartel.yadm --yes || return
omarchy-restart-shell
