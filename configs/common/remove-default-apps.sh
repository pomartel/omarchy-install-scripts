# Remove only installed web apps. `omarchy-webapp-remove` accepts one app name
# per invocation, so passing the list as separate arguments would form one name.
for webapp in \
  "Basecamp" \
  "Discord" \
  "Google Contacts" \
  "Google Maps" \
  "Google Messages" \
  "Google Photos" \
  "HEY" \
  "Tailscale" \
  "WhatsApp" \
  "X" \
  "YouTube" \
  "Zoom"; do
  if [[ -e "$HOME/.local/share/applications/$webapp.desktop" ]]; then
    omarchy-webapp-remove "$webapp" >/dev/null
  fi
done

omarchy-pkg-drop fcitx5-chewing fcitx5-chinese-addons fcitx5-hangul fcitx5-mozc fcitx5-table-extra
omarchy-pkg-drop google-chrome herdr libreoffice-fresh playwright-cli
rm -f -- "$HOME/.local/share/applications/Herdr.desktop"
# Older Omarchy releases left a wrapper that would download Playwright again.
rm -f -- "$HOME/.local/bin/playwright-cli"

if omarchy-pkg-present superwhisper-bin; then
  omarchy-remove-dictation-superwhisper
fi
