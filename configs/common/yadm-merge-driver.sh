# Let Git merge JSON and TOML settings key by key during YADM pulls and rebases.
# ~/.gitattributes (tracked by YADM) selects the driver; the script that runs it,
# ~/bin/yadm/yadm-merge-structured, is also tracked by YADM.
yadm gitconfig merge.structured.name "Key-by-key JSON/TOML merge"
# shellcheck disable=SC2016 # Git expands $HOME when it runs the driver.
yadm gitconfig merge.structured.driver '"$HOME/bin/yadm/yadm-merge-structured" %O %A %B %P'
