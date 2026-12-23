# Omarchy Install Scripts

Package and configuration scripts for my `lenovo` and `asus` laptops. Install
owns packages and system setup; YADM owns user configuration, including
host-specific variants, and Install never overwrites it.

## Layout

- `packages/` and `configs/`: sourced fragments in `common/`, `lenovo/`, `asus/`.
  They run as common packages, laptop packages, common configs, then laptop
  configs, lexically within each group (`_` prefix for prerequisites).
- `migrations/{lenovo,asus}/`: pending relative symlinks to those fragments.
- `scripts/runner.sh` and `scripts/paths.sh`: shared execution and path rules.

## Commands

Run from the repository root; `$HOSTNAME` must be `lenovo` or `asus`.

- `./update.sh`: `git pull --ff-only`, apply pending migrations, then fast-forward
  existing browser-tab-focus and icloud-reminders-keyboard-shortcuts clones.
  Reload changed extensions in Brave and refresh affected tabs.
- `./apply-migrations.sh`: run this laptop's pending migrations.
- `./bootstrap.sh`: fresh install, with a destructive YADM reset and
  `yadm bootstrap` (YADM's own Git settings, in `~/.config/yadm/bootstrap`), then
  every applicable script. Queues stay unchanged.
- `./bootstrap.sh --resume`: use after YADM restoration and its bootstrap have
  completed. Checks for a YADM commit, skips all restoration steps (including
  reset and decryption), and reruns all applicable package and config scripts
  from the beginning. It does not track progress or change the queues.
- `./queue-migration.sh PATH lenovo|asus|common`: queue a script (`common` means
  both laptops; laptop scripts may only target their own laptop).
- `./scripts/check.sh`: syntax, ShellCheck, shfmt, diff and link checks, without
  running installers. The pre-commit hook runs it.

## Migration behavior

Links run the script's current contents. Each success removes its link; the first
failure stops the run and keeps the remaining links. The runner then commits and
pushes only the removed links, leaving other staged changes alone. Invalid,
broken, or conflicting links are rejected and kept.

A script that calls `install_defer` (prerequisite not ready, such as the Maison
printer) is deferred: bootstrap continues and prints the queue commands to retry
it; a migration stops and keeps its link. Both exit nonzero.

A script containing `# install: once` (a removal or handover) is skipped by
bootstrap and deleted by the run that consumes its last queued link.

## Notes

- Brave runs through wl-relabel (`packages/common/wl-relabel.sh`); YADM owns the
  launcher, desktop entry, rules, and Hyprland popup rule. Restart Brave after install.
- Hex (`packages/common/hex.sh`) dictates in French with Copilot or the mouse button;
  YADM owns its settings and the dictation wrapper.
