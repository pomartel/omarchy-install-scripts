# iCloud CLI: preserve an existing installation (including development builds).
# Fresh installations use the official stable PyPI release.
omarchy-pkg-add uv
if ! uv tool list | grep -q '^pyicloud v'; then
  uv tool install 'pyicloud[cli]'
fi
"$HOME/.local/bin/icloud" --version
