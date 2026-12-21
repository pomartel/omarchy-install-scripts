# keyd reads the MyASUS key (F12, KEY_PROG1) as a scroll event. Send
# KEY_BOOKMARKS (XF86Favorites) instead, as F12 does on the lenovo.
sudo tee /etc/udev/hwdb.d/90-myasus-key.hwdb >/dev/null <<'EOF'
evdev:name:Asus WMI hotkeys:dmi:bvn*:bvr*:bd*:svnASUS*:pn*UX5406SA*:*
 KEYBOARD_KEY_86=bookmarks
EOF
sudo systemd-hwdb update
sudo udevadm trigger --action=change --subsystem-match=input --parent-match=/sys/devices/platform/asus-nb-wmi
