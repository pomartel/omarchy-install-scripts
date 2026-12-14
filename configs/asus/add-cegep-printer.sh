# Driverless (IPP Everywhere) queue: CUPS reads the printer's capabilities while
# creating it, so this only works on the Cégep network. YADM owns the default printer.
if LC_ALL=C lpstat -p Cegep >/dev/null 2>&1; then
  return
fi

cegep_uri=ipp://NPI600539.local:631/ipp/print
if ! ipptool -T 10 -t "$cegep_uri" get-printer-attributes.test; then
  install_defer 'Connect to the Cégep network, then retry adding the Cegep printer.'
  return
fi

# configure-printers.sh runs before this script, so set the error policy here too.
sudo lpadmin -p Cegep -E -v "$cegep_uri" -m everywhere -D Cégep -o printer-error-policy=retry-job
