# Espanso text expander. YADM provides espanso.service and its
# graphical-session.target link; `espanso service register` would overwrite them.
omarchy-pkg-aur-add espanso-wayland
# `espanso start` fails when espanso already runs; starting the unit does not.
systemctl --user start espanso.service
