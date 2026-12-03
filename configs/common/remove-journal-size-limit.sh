# install: once
# Omarchy caps the journal itself (10-omarchy.conf, read after this drop-in),
# so the 500M limit no longer applies and goes.
journald_conf=/etc/systemd/journald.conf.d/00-max-use.conf
if [[ -e $journald_conf ]]; then
  sudo rm -- "$journald_conf"
fi
