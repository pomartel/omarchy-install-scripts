# iPhone comme webcam : client DroidCam (USB par usbmuxd) vers une caméra v4l2loopback.
# linux-omarchy-v4l2loopback est précompilé et signé avec le noyau, donc il se
# charge sous Secure Boot (lockdown=integrity), contrairement à v4l2loopback-dkms.
# Il fournit V4L2LOOPBACK-MODULE, la dépendance du paquet droidcam.
omarchy-pkg-add linux-omarchy-v4l2loopback v4l2loopback-utils usbmuxd
omarchy-pkg-aur-add droidcam

echo v4l2loopback | sudo tee /etc/modules-load.d/phone-webcam.conf >/dev/null
echo 'options v4l2loopback devices=1 video_nr=10 card_label="iPhone" exclusive_caps=1' |
  sudo tee /etc/modprobe.d/phone-webcam.conf >/dev/null

# v4l2loopback n'émet aucun événement quand la caméra devient active, donc un
# navigateur déjà ouvert peut ne pas la voir. Le plugin pomartel.phone-webcam
# l'émet par ce fichier.
sudo tee /etc/udev/rules.d/71-phone-webcam.rules >/dev/null <<'RULE'
ACTION=="add", SUBSYSTEM=="video4linux", ATTR{name}=="iPhone", RUN+="/usr/bin/chgrp wheel /sys%p/uevent", RUN+="/usr/bin/chmod g+w /sys%p/uevent"
RULE
sudo udevadm control --reload

# droidcam charge aussi v4l2loopback-dc (module DKMS absent) : retirer cette ligne,
# y compris après chaque mise à jour du paquet.
sudo mkdir -p /etc/pacman.d/hooks
sudo tee /etc/pacman.d/hooks/droidcam-modules-load.hook >/dev/null <<'HOOK'
[Trigger]
Operation = Install
Operation = Upgrade
Type = Path
Target = etc/modules-load.d/droidcam.conf

[Action]
Description = DroidCam : retirer v4l2loopback-dc de modules-load.d
When = PostTransaction
Exec = /usr/bin/sed -i '/^v4l2loopback-dc$/d' /etc/modules-load.d/droidcam.conf
HOOK
sudo sed -i '/^v4l2loopback-dc$/d' /etc/modules-load.d/droidcam.conf

# Après une mise à jour du noyau sans redémarrage, le module n'existe que pour le
# nouveau noyau; modules-load.d le chargera au prochain démarrage.
if ! modinfo v4l2loopback >/dev/null 2>&1; then
  for webcam_kernel in /usr/lib/modules/*/vmlinuz; do
    webcam_kernel=${webcam_kernel%/vmlinuz}
    webcam_kernel=${webcam_kernel##*/}
    if [[ $webcam_kernel != "$(uname -r)" ]] && modinfo -k "$webcam_kernel" v4l2loopback >/dev/null 2>&1; then
      install_defer "Redémarrer sur le noyau $webcam_kernel pour charger v4l2loopback."
      unset webcam_kernel
      return
    fi
  done
  unset webcam_kernel
  echo "Module v4l2loopback introuvable pour les noyaux installés. Vérifier linux-omarchy-v4l2loopback." >&2
  return 1
fi
sudo modprobe v4l2loopback
