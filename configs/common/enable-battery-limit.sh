# At boot on asus, UPower probes BAT0 before asus_wmi adds
# charge_control_end_threshold (no uevent follows), so it reports the charge
# limit as unsupported. Delay UPower until the attribute exists, then 1 s more:
# it appears as the ASUS battery hook registers, and UPower starting within
# milliseconds of it still found no support.
if [[ $HOSTNAME == asus ]]; then
  upower_dropin=/etc/systemd/system/upower.service.d/10-wait-charge-threshold.conf
  upower_settings=$'[Service]\n'"ExecStartPre=-/usr/bin/timeout 10 sh -c 'until [ -e /sys/class/power_supply/BAT0/charge_control_end_threshold ]; do sleep 0.2; done; sleep 1'"

  if [[ ! -f $upower_dropin || $(<"$upower_dropin") != "$upower_settings" ]]; then
    printf '%s\n' "$upower_settings" | sudo install -D -m 0644 /dev/stdin "$upower_dropin"
    sudo systemctl daemon-reload
    sudo systemctl restart upower
  fi
fi

# Cap charging at 80% through UPower, which keeps the setting across reboots,
# unless it is already on or a one-time full charge runs.
battery_status=$(omarchy-battery-limit status)
case $battery_status in
off) omarchy-battery-limit on ;;
on | once) ;;
*)
  printf 'Cannot confirm battery charge limit (status: %s).\n' "$battery_status" >&2
  return 1
  ;;
esac
unset battery_status
