# At boot, UPower probes BAT0 before asus_wmi adds charge_control_end_threshold
# (no uevent follows), so it reports the charge limit as unsupported and the
# Omarchy battery plugin cannot set it. Delay UPower until the attribute exists.
upower_dropin=/etc/systemd/system/upower.service.d/10-wait-charge-threshold.conf
upower_settings=$(
  cat <<'EOF'
# asus_wmi adds charge_control_end_threshold after UPower's boot probe.
[Service]
ExecStartPre=/bin/sh -c 'for i in $(seq 50); do ls /sys/class/power_supply/BAT*/charge_control_end_threshold >/dev/null 2>&1 && exit 0; sleep 0.2; done; exit 0'
EOF
)

if [[ ! -f $upower_dropin || $(<"$upower_dropin") != "$upower_settings" ]]; then
  printf '%s\n' "$upower_settings" | sudo install -D -m 0644 /dev/stdin "$upower_dropin"
  sudo chmod 0755 "${upower_dropin%/*}"
  sudo systemctl daemon-reload
  sudo systemctl restart upower
fi

# Cap charging at 80% unless it is already on or a one-time full charge runs.
if [[ $(omarchy-battery-limit status) == off ]]; then
  omarchy-battery-limit on
fi
unset upower_dropin upower_settings
