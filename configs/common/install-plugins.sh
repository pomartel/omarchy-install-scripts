plugins=$(omarchy-plugin-list --json) || return

# Each entry is PLUGIN_ID=GITHUB_REPOSITORY. YADM manages plugin activation and
# placement in each host's shell.json.
for plugin in \
  pomartel.dot-companion=pomartel/dot-companion \
  pomartel.iphone-webcam=pomartel/omarchy-iphone-webcam \
  pomartel.omacal=pomartel/omacal \
  pomartel.omatasks=pomartel/omatasks \
  pomartel.yadm=pomartel/omarchy-yadm \
  tornikegomareli.spaces=pomartel/omarchy-spaces \
  ianm.capture-overlay=imcmurray/omarchy-capture-overlay \
  crmne.hyprmoncfg=crmne/omarchy-hyprmoncfg \
  io.weirdware.blueferry=erikwb/omarchy-blueferry; do
  if ! jq -e --arg id "${plugin%%=*}" 'any(.[]; .id == $id)' <<<"$plugins" >/dev/null; then
    omarchy-plugin-add "https://github.com/${plugin#*=}.git" --yes || return
  fi
done
