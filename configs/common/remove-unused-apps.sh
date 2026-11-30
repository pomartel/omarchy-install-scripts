# install: once
# Herdr, OneDrive, Waycal and the Flea shelf plugin are no longer used, and YADM
# no longer tracks their configuration. Remove them with their leftover state.
omarchy-pkg-drop herdr-bin onedrive-abraunegg waycal

if omarchy-plugin-list --json | jq -e 'any(.[]; .id == "io.github.thisisgm.flea-shelf")' >/dev/null; then
  omarchy-plugin-remove io.github.thisisgm.flea-shelf --yes
fi

rm -rf -- ~/.config/herdr ~/.local/state/herdr ~/.config/onedrive ~/.config/waycal
rm -f -- ~/.local/bin/herdr-auto-update ~/.codex/herdr-codex-title-sync.sh

# A standalone gws binary shadowed the version mise pins (packages/common/gws.sh).
rm -f -- ~/.local/bin/gws
