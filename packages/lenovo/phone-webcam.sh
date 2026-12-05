# Téléphone Android comme webcam : scrcpy écrit dans une caméra v4l2loopback.
# linux-omarchy-v4l2loopback est précompilé et signé avec le noyau, donc il se
# charge sous Secure Boot (lockdown=integrity), contrairement à v4l2loopback-dkms.
omarchy-pkg-add linux-omarchy-v4l2loopback v4l2loopback-utils scrcpy android-tools

echo v4l2loopback | sudo tee /etc/modules-load.d/phone-webcam.conf >/dev/null
echo 'options v4l2loopback devices=1 video_nr=10 card_label="Telephone" exclusive_caps=1' |
  sudo tee /etc/modprobe.d/phone-webcam.conf >/dev/null
sudo modprobe v4l2loopback
