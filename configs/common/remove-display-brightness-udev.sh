# install: once
# The pomartel.power-brightness shell plugin (tracked by YADM) now sets the
# panel brightness on AC changes, so the root udev rule goes.
brightness_rule=/etc/udev/rules.d/99-display-brightness.rules
if [[ -e $brightness_rule ]]; then
  sudo rm -- "$brightness_rule"
  sudo udevadm control --reload-rules
fi
