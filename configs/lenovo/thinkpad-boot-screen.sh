# Third-party Plymouth theme, built into the initramfs: pin the reviewed commit.
thinkpad_theme="$HOME/.config/omarchy/themes/thinkpad"
thinkpad_commit=6c72feb510f685900fbf06e9216d9b9b5e16fc22

if [[ ! -d $thinkpad_theme ]]; then
  git clone --quiet https://github.com/Yilmaz41/Thinkpad-boot-screen "$thinkpad_theme"
  git -C "$thinkpad_theme" checkout --quiet --detach "$thinkpad_commit"
fi
if [[ $(git -C "$thinkpad_theme" rev-parse HEAD) != "$thinkpad_commit" ]]; then
  echo "The ThinkPad boot theme is not at the reviewed commit; inspect $thinkpad_theme first." >&2
  return 1
fi

omarchy-plymouth-set-by-theme thinkpad
