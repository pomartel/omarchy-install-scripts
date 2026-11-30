# DroidCam with iPhone USB support and a persistent virtual webcam
omarchy-pkg-add linux-headers v4l2loopback-dkms usbmuxd
omarchy-pkg-aur-add droidcam

echo v4l2loopback | sudo tee /etc/modules-load.d/droidcam.conf >/dev/null
echo 'options v4l2loopback devices=1 video_nr=10 card_label="DroidCam" exclusive_caps=1' |
  sudo tee /etc/modprobe.d/droidcam.conf >/dev/null

# Package upgrades restore v4l2loopback-dc in the modules-load file; fix it back.
sudo mkdir -p /etc/pacman.d/hooks
sudo tee /etc/pacman.d/hooks/droidcam-v4l2loopback.hook >/dev/null <<'HOOK'
[Trigger]
Operation = Install
Operation = Upgrade
Type = Path
Target = etc/modules-load.d/droidcam.conf

[Action]
Description = DroidCam : v4l2loopback-dc -> v4l2loopback
When = PostTransaction
Exec = /usr/bin/sed -i 's/^v4l2loopback-dc$/v4l2loopback/' /etc/modules-load.d/droidcam.conf
HOOK

if ! modinfo -k "$(uname -r)" v4l2loopback >/dev/null; then
  echo "ERROR: v4l2loopback was not built for kernel $(uname -r)." >&2
  return 1
fi
sudo modprobe v4l2loopback

sudo systemctl start usbmuxd.service
