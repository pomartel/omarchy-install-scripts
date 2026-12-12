# HTTPS only while a local Poll command holds a connection.
omarchy-pkg-add nginx

nginx_dir=$(dirname -- "$(realpath -- "${BASH_SOURCE[0]}")")
sudo install -Dm644 "$nginx_dir/poll-dev.conf" /etc/nginx/poll-dev.conf
sudo install -Dm644 "$nginx_dir/nginx-poll.conf" /etc/systemd/system/nginx.service.d/poll.conf
sudo install -m644 "$nginx_dir/poll-dev.socket" "$nginx_dir/poll-dev@.service" /etc/systemd/system/
sudo systemctl daemon-reload
if systemctl is-enabled --quiet nginx.service; then
  sudo systemctl stop nginx.service
fi
sudo systemctl disable nginx.service
sudo systemctl enable --now poll-dev.socket
unset nginx_dir
