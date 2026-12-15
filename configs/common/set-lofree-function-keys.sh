# Keep the ASUS keyboard's Fn-lock setting intact.
for keyboard_conf in /etc/modprobe.d/{omarchy-toprow,hid_apple}.conf; do
  if [[ -f $keyboard_conf ]] && grep -qx 'options hid_apple fnmode=1' "$keyboard_conf"; then
    sudo sed -i 's/^options hid_apple fnmode=1$/options hid_apple fnmode=2/' "$keyboard_conf"
  fi
done
unset keyboard_conf

if ! modprobe -c | grep -x 'options hid_apple fnmode=2' >/dev/null; then
  echo 'options hid_apple fnmode=2' | sudo tee -a /etc/modprobe.d/hid_apple.conf >/dev/null
fi

if [[ -e /sys/module/hid_apple/parameters/fnmode ]]; then
  echo 2 | sudo tee /sys/module/hid_apple/parameters/fnmode >/dev/null
fi
