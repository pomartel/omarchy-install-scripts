# Native filesystem notifications for the qs-yadm plugin, isolated from system Python.
# The plugin requires watchdog 6, while Arch ships python-watchdog 7.
qs_yadm_venv="$HOME/.local/share/qs-yadm/venv"
# A Python minor upgrade leaves the venv's packages under the old version's path.
# Rerun this script after one; it rebuilds the venv only when watchdog is missing.
if ! "$qs_yadm_venv/bin/python" -c 'import watchdog' >/dev/null 2>&1; then
  python3 -m venv --clear "$qs_yadm_venv"
fi
"$qs_yadm_venv/bin/python" -m pip install 'watchdog>=6,<7'
