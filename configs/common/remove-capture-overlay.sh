# install: once

# Install owns the plugin files; YADM owns the Hyprland and shell settings.
if ! pacman -Q omareel >/dev/null 2>&1; then
  install_defer 'Install Omareel before removing Capture Overlay.'
  return
fi
if grep -Fq 'ianm.capture-overlay' "$HOME/.config/hypr/hyprland.lua" "$HOME/.config/hypr/bindings.lua" "$HOME/.config/omarchy/shell.json"; then
  install_defer 'Sync the updated YADM configuration before removing Capture Overlay.'
  return
fi
if pgrep -f '^gpu-screen-recorder( |$)|^wf-recorder( |$)' >/dev/null; then
  install_defer 'Finish the active screen recording before removing Capture Overlay.'
  return
fi

capture_plugin="$HOME/.config/omarchy/plugins/ianm.capture-overlay"
if [[ -d $capture_plugin/.git && -n $(git -C "$capture_plugin" status --porcelain) ]]; then
  install_defer 'Capture Overlay has local changes; preserve them before removing the plugin.'
  return
fi

# Remove only the plugin's marked block from the untracked menu extension.
capture_menu="$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"
if [[ -f $capture_menu ]] && grep -Fq 'ianm.capture-overlay' "$capture_menu"; then
  if (cd "$HOME" && yadm ls-files --error-unmatch .config/omarchy/extensions/omarchy-menu.jsonc >/dev/null 2>&1); then
    install_defer 'Remove the Capture Overlay menu entries through YADM first.'
    return
  fi
  python3 - "$capture_menu" <<'PY'
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
before = path.read_text()
after, count = re.subn(
    r"(?ms)^[ \t]*// ianm\.capture-overlay:begin\n.*?^[ \t]*// ianm\.capture-overlay:end\n?",
    "",
    before,
)
if count != 1 or "ianm.capture-overlay" in after:
    sys.exit("Unexpected Capture Overlay menu entries; review them before retrying.")
path.write_text(after)
PY
fi

if [[ -e $capture_plugin || -L $capture_plugin ]]; then
  omarchy-plugin-remove ianm.capture-overlay --yes
fi
unset capture_plugin capture_menu
