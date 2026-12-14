# Obsidian rewrites obsidian.json constantly, so YADM ignores it and only tracks the
# settings inside each vault. Register the vaults here so they open by name.
obsidian_config="$HOME/.config/obsidian/obsidian.json"
mkdir -p "${obsidian_config%/*}"
[[ -s $obsidian_config ]] || echo '{}' >"$obsidian_config"

# Vault IDs are arbitrary; a vault already registered keeps its own.
obsidian_updated=$(jq -c --arg root "$HOME/Obsidian" '
  reduce (["00000000000000a1", "Perso"], ["00000000000000a2", "Enfants"]) as [$id, $name] (.;
    "\($root)/\($name)" as $path
    | if any(.vaults[]?; .path == $path) then .
      else .vaults[$id] = {path: $path, ts: (now * 1000 | floor)} end)
' "$obsidian_config")

if [[ $obsidian_updated != "$(jq -c . "$obsidian_config")" ]]; then
  if pgrep -f /usr/lib/obsidian/app.asar >/dev/null; then
    install_defer 'Close Obsidian, which overwrites its vault list, then retry.'
    return
  fi
  printf '%s\n' "$obsidian_updated" >"$obsidian_config"
  # The theme hook only reaches registered vaults.
  omarchy-theme-set-obsidian
  echo 'Obsidian: sign in to Sync for Perso, and reconnect Remotely Save to Dropbox for Enfants.'
fi
