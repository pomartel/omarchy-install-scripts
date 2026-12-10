# Computer use for agents on Hyprland. Claude Code and Codex run without approval
# prompts, so HYPRUSE_BACKGROUND keeps hypruse's input on the agent's own
# workspaces instead of mine.
omarchy-pkg-aur-add hypruse

if claude mcp get hypruse >/dev/null 2>&1; then
  echo "hypruse is already registered with Claude Code."
else
  claude mcp add -s user hypruse -e HYPRUSE_BACKGROUND=1 -- /usr/bin/hypruse
fi

if ! command -v codex >/dev/null; then
  echo "Codex is not installed; skipping its hypruse registration."
elif codex mcp get hypruse >/dev/null 2>&1; then
  echo "hypruse is already registered with Codex."
else
  codex mcp add hypruse --env HYPRUSE_BACKGROUND=1 -- /usr/bin/hypruse
fi
