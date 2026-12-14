if ! printers=$(LC_ALL=C lpstat -p 2>&1); then
  [[ $printers == 'lpstat: No destinations added.' ]] && return 0
  printf '%s\n' "$printers" >&2
  return 1
fi

while read -r kind printer _; do
  [[ $kind == printer ]] || continue
  sudo lpadmin -p "$printer" -o printer-error-policy=retry-job
done <<<"$printers"
