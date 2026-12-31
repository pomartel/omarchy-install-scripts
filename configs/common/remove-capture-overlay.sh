# install: once

if grep -Fq 'ianm.capture-overlay' "$HOME/.config/hypr/"{hyprland,bindings}.lua "$HOME/.config/omarchy/shell.json"; then
  install_defer 'Sync YADM before removing Capture Overlay.'
  return
fi

menu="$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"
if [[ -f $menu ]]; then
  sed -i '/^[[:space:]]*\/\/ ianm\.capture-overlay:begin$/,/^[[:space:]]*\/\/ ianm\.capture-overlay:end$/d' "$menu"
fi
unset menu

if [[ -d $HOME/.config/omarchy/plugins/ianm.capture-overlay ]]; then
  omarchy-plugin-remove ianm.capture-overlay --yes
fi
