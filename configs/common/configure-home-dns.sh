# Send DNS queries to Quad9 over TLS on the home Wi-Fi only. Other networks keep
# the DNS they provide, so captive portals and internal names still work.
if ! nmcli connection show id pouding >/dev/null; then
  install_defer 'Connect to the pouding Wi-Fi, then retry.'
  return
fi

sudo nmcli connection modify id pouding \
  connection.dns-over-tls yes \
  ipv4.dns '9.9.9.9#dns.quad9.net 149.112.112.112#dns.quad9.net' \
  ipv4.ignore-auto-dns yes \
  ipv6.ignore-auto-dns yes

# Apply without dropping Wi-Fi when connected; otherwise the next connection does.
wifi_device=$(nmcli -g GENERAL.DEVICES connection show id pouding)
[[ -z $wifi_device ]] || sudo nmcli device reapply "$wifi_device"
unset wifi_device
