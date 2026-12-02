# Cap charging at 80% through UPower, which keeps the setting across reboots.
if [[ $(omarchy-battery-limit status) == on ]]; then
  return 0
fi

omarchy-battery-limit on
