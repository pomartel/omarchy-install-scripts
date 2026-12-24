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

# Le délai OTP est une préférence locale hors du JSON partagé par YADM.
# Utiliser le verrou et l'écriture atomique de BlueFerry sans toucher au jumelage.
blueferry_otp_changed=$(
  python - <<'PYTHON'
from blueferry.config import LOCAL_ENV_PATH, MAX_CONFIG_FILE_BYTES, read_local_env
from blueferry.private_files import atomic_write_private_text, private_file_lock, read_private_text

key = "BLUEFERRY_OTP_CLEAR_SECONDS"
with private_file_lock(LOCAL_ENV_PATH):
    if read_local_env().get(key) == "60":
        print("no")
    else:
        content = read_private_text(LOCAL_ENV_PATH, maximum_bytes=MAX_CONFIG_FILE_BYTES)
        lines = [line for line in content.splitlines() if line.split("=", 1)[0].strip() != key]
        lines.append(f"{key}=60")
        atomic_write_private_text(LOCAL_ENV_PATH, "\n".join(lines) + "\n",
                                  maximum_bytes=MAX_CONFIG_FILE_BYTES)
        print("yes")
PYTHON
)
if [[ $blueferry_otp_changed == yes ]]; then
  systemctl --user try-restart blueferry.service
fi
unset blueferry_otp_changed
blueferry otp status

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
