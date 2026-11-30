# Add a "Host: <laptop>" trailer to every YADM commit, so pomartel.yadm can show
# which laptop made a change. The hook is tracked by YADM.
yadm gitconfig core.hooksPath "$HOME/.config/yadm/git-hooks"
