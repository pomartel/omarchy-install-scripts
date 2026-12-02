#!/bin/bash

cd -- "$(dirname -- "${BASH_SOURCE[0]}")" || exit
source ./scripts/runner.sh || exit
install_validate_hostname
git config core.hooksPath .githooks

# post_clone applies shared preferences, including TOML, immediately.
omarchy-pkg-add yadm python-tomlkit

yadm clone --no-bootstrap -f "git@github.com:pomartel/config-files.git"

echo "Force-resetting work-tree (discarding local conflicting files)..."
yadm reset --hard

echo "Creating symlinks for alternate files"
yadm alt

echo "Decrypting secret files"
yadm decrypt

echo "Applying YADM repository settings"
yadm bootstrap

install_run --all
