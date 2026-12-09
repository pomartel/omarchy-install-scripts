plugins=$(omarchy-plugin-list --json) || return

# Each entry is PLUGIN_ID=GITHUB_REPOSITORY. YADM manages plugin activation and
# placement in each host's shell.json.
for plugin in \
  pomartel.dot-companion=pomartel/dot-companion \
  pomartel.omacal=pomartel/omacal \
  pomartel.omatasks=pomartel/omatasks \
  pomartel.yadm=pomartel/omarchy-yadm \
  tornikegomareli.spaces=pomartel/omarchy-spaces \
  crmne.hyprmoncfg=crmne/omarchy-hyprmoncfg; do
  # A plugin that got its own repository leaves YADM first: installed before,
  # its files would go with the next YADM pull.
  if [[ -n $(yadm ls-files -- "$HOME/.config/omarchy/plugins/${plugin%%=*}") ]]; then
    install_defer "YADM still tracks ${plugin%%=*}: pull YADM, then retry."
    return
  fi
  if ! jq -e --arg id "${plugin%%=*}" 'any(.[]; .id == $id)' <<<"$plugins" >/dev/null; then
    omarchy-plugin-add "https://github.com/${plugin#*=}.git" --yes || return
  fi
done
