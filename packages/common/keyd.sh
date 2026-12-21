# keyd keyboard remapper
omarchy-pkg-add keyd

# keyd runs as root and its command() action executes as root, so it reads
# root-owned copies of the YADM files rather than symlinks to user-writable data.
# Rerun this script after changing a file in ~/.config/keyd.
echo "Installing keyd config..."
for keyd_file in common default.conf lofree.conf; do
  keyd_conf=/etc/keyd/$keyd_file
  if [[ -L $keyd_conf ]]; then
    # Remove the old symlink so install cannot write through it into $HOME.
    sudo rm -- "$keyd_conf"
  fi
  sudo install -D -m 0644 -o root -g root "$HOME/.config/keyd/$keyd_file" "$keyd_conf"
done
unset keyd_file keyd_conf

# Allow the leader indicator to write LED events to keyd's virtual keyboard.
echo "Installing keyd leader LED permissions..."
sudo install -m 644 "$HOME/.config/udev/rules.d/70-hypr-leader-led.rules" "/etc/udev/rules.d/70-hypr-leader-led.rules"
sudo udevadm control --reload-rules
sudo udevadm trigger --action=change --subsystem-match=input

sudo systemctl enable keyd
sudo systemctl restart keyd
