# BlueFerry : messages de l'iPhone (iMessage, SMS, RCS) par Bluetooth, sans Mac.
# Le jumelage se fait ensuite à la main avec blueferry-quickshell.
omarchy-pkg-aur-add blueferry-backend blueferry-quickshell

if [[ ! -f ~/.config/blueferry/local.env ]]; then
  install_defer "Jumeler l'iPhone dans BlueFerry, puis réessayer."
  return
fi

# Laisser le son sur l'iPhone. BlueFerry retient ce choix, mais l'iPhone doit être connecté.
blueferry audio phone || install_defer "Connecter l'iPhone dans BlueFerry, puis réessayer."

# Effacer les codes copiés après 60 s (réglage local, hors du JSON suivi par YADM).
if ! grep -qx 'BLUEFERRY_OTP_CLEAR_SECONDS=60' ~/.config/blueferry/local.env; then
  echo 'BLUEFERRY_OTP_CLEAR_SECONDS=60' >>~/.config/blueferry/local.env
  systemctl --user try-restart blueferry.service
fi
