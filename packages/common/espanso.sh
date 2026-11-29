# Espanso text expander
omarchy-pkg-aur-add espanso-wayland
espanso service register
# `espanso start` fails when espanso already runs; starting the unit does not.
systemctl --user start espanso.service
