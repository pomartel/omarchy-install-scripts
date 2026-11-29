# install: once
# One-time handover: YADM now tracks ~/Documents, ~/Pictures, ~/Videos, ~/Cours
# and ~/.config/user-dirs.dirs. Git refuses to pull them over untracked copies,
# which blocks qs-yadm's automatic pull, so remove those copies and pull once.
# The links come back identical; the previous user-dirs.dirs is kept as a backup.
for path in Documents Pictures Videos Cours .config/user-dirs.dirs; do
  if yadm ls-files --error-unmatch "$HOME/$path" >/dev/null 2>&1; then
    continue
  fi
  if [[ -L $HOME/$path ]]; then
    rm -- "$HOME/$path"
  elif [[ $path == .config/user-dirs.dirs && -f $HOME/$path ]]; then
    mv -- "$HOME/$path" "$HOME/$path.before-yadm"
  elif [[ -e $HOME/$path ]]; then
    echo "$HOME/$path is not a link; move it aside, then rerun this migration." >&2
    return 1
  fi
done

yadm pull --ff-only
if [[ -f $HOME/.config/user-dirs.dirs.before-yadm ]] &&
  ! diff -u "$HOME/.config/user-dirs.dirs.before-yadm" "$HOME/.config/user-dirs.dirs"; then
  echo 'Asus had different XDG user directories; review the diff above.'
fi
