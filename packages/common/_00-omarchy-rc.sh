# Stable and RC share the same packages. Refresh their repositories without
# relinking agent skills through the YADM-managed ~/.claude/skills symlink.
case "$(omarchy-channel-current)" in
rc | stable) ;;
*)
  echo "Expected an Omarchy stable or RC installation." >&2
  return 1
  ;;
esac

[[ $(omarchy-version-channel) == rc ]] && return
omarchy-refresh-pacman rc
[[ $(omarchy-version-channel) == rc ]]
