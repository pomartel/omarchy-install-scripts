# BlueFerry : messages et appels de l'iPhone par Bluetooth, sans Mac.
# Le jumelage et l'activation des appels se font ensuite à la main avec
# blueferry-quickshell. oFono gère les appels.
omarchy-pkg-aur-add blueferry-backend blueferry-quickshell ofono

# YADM fournit la règle D-Bus et confie l'audio des appels à oFono dans WirePlumber.
ofono_policy="$HOME/.config/ofono/ofono-local.conf"
if [[ ! -f $ofono_policy || ! -f $HOME/.config/wireplumber/wireplumber.conf.d/51-bluez-ofono.conf ]]; then
  install_defer "Restore the oFono and WirePlumber configuration with YADM first."
  return
fi
sudo install -Dm644 "$ofono_policy" /etc/dbus-1/system.d/ofono-local.conf
sudo systemctl reload dbus
systemctl --user try-restart wireplumber
sudo systemctl enable ofono
sudo systemctl restart ofono
unset ofono_policy
