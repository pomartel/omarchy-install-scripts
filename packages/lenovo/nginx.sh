# HTTPS only while a local Poll command holds a connection.
omarchy-pkg-add nginx

nginx_dir="$HOME/.config/nginx/systemd"
if [[ ! -f $HOME/.config/nginx/nginx.conf || ! -d $nginx_dir ]]; then
  install_defer "Restore the Nginx configuration with YADM first."
  return
fi
sudo install -Dm644 "$nginx_dir/nginx-poll.conf" /etc/systemd/system/nginx.service.d/poll.conf
sudo install -m644 "$nginx_dir/poll-dev.socket" "$nginx_dir/poll-dev@.service" /etc/systemd/system/
sudo systemctl daemon-reload
if systemctl is-enabled --quiet nginx.service; then
  sudo systemctl stop nginx.service
fi
sudo systemctl disable nginx.service
sudo systemctl enable --now poll-dev.socket
unset nginx_dir
