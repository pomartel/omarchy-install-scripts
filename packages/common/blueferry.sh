# BlueFerry : messages de l'iPhone (iMessage, SMS, RCS) par Bluetooth, sans Mac.
# Le jumelage se fait ensuite à la main avec blueferry-quickshell.
omarchy-pkg-aur-add blueferry-backend blueferry-quickshell

# Les appels BlueFerry sont désactivés par défaut et gérés par YADM.
# Le routage multimédia dépend de l'iPhone jumelé : laisser le son sur le
# téléphone, sans couper les messages et notifications Bluetooth.
if [[ ! -f ${XDG_CONFIG_HOME:-$HOME/.config}/blueferry/local.env ]]; then
  install_defer "Jumeler l'iPhone dans BlueFerry, puis réessayer."
  return
fi

if ! blueferry_audio_status=$(blueferry audio); then
  printf '%s\n' "$blueferry_audio_status"
  if [[ $blueferry_audio_status == *'Remembered audio choice: phone.'* ]]; then
    unset blueferry_audio_status
    return
  fi
  if [[ $blueferry_audio_status == *'The iPhone is not connected over Bluetooth Classic.'* || $blueferry_audio_status == *"Waiting for bluetoothd to report the iPhone's audio state."* ]]; then
    unset blueferry_audio_status
    install_defer "Connecter l'iPhone dans BlueFerry, puis réessayer."
    return
  fi
  unset blueferry_audio_status
  return 1
fi

if [[ $blueferry_audio_status != *'Remembered audio choice: phone.'* ]]; then
  blueferry audio phone
  blueferry_audio_status=$(blueferry audio)
fi
printf '%s\n' "$blueferry_audio_status"
[[ $blueferry_audio_status == *'Remembered audio choice: phone.'* ]] || return 1
unset blueferry_audio_status
