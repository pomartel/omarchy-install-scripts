# install: once
# The ChatGPT Desktop reconnect workaround (openai/codex#17003) is no longer
# needed. Remove the root-owned sleep hook its installer copied, since deleting
# the installer alone leaves the hook running after every wake.
chatgpt_reconnect_hook=/usr/lib/systemd/system-sleep/90-chatgpt-reconnect

if [[ -e $chatgpt_reconnect_hook || -L $chatgpt_reconnect_hook ]]; then
  sudo rm -- "$chatgpt_reconnect_hook"
fi
