# Omarchy Install Scripts

Package and configuration scripts for my `lenovo` and `asus` laptops.
Shared scripts live in `packages/common/` and `configs/common/`; laptop-specific
scripts use the corresponding `lenovo/` or `asus/` directory.

## Organization

- Root commands provide the user-facing interface.
- `scripts/runner.sh` shares execution, timing, and reporting logic.
- `packages/` and `configs/` contain sourced fragments, grouped by host scope.
- `migrations/lenovo/` and `migrations/asus/` hold pending links for each laptop.

YADM owns shared user configuration and host-specific configuration variants.
Install owns package installation and system setup; it must not overwrite
YADM-managed configuration. Migration links schedule that work for each laptop.

## Running

Run from the repository root. Bootstrap and migration execution validate
`$HOSTNAME` and use `scripts/runner.sh`:

- `./update.sh`: pull with `--ff-only`, then apply pending migrations. A failed
  pull stops the command; an already-up-to-date pull still runs pending migrations.
- `./apply-migrations.sh`: run only this laptop's pending migrations.
- `./bootstrap.sh`: fresh installation, including a destructive YADM reset,
  followed by all applicable scripts. Migration queues remain unchanged.

Execution order is common packages, laptop packages, common configs, then laptop
configs, with lexical ordering within each group.

A script whose external prerequisite is not ready yet, such as the Maison
printer, is reported as deferred. Bootstrap
continues with the remaining scripts, then exits nonzero and prints the
`./queue-migration.sh` commands to retry them later. A deferred migration stops
the run and keeps its link, like a failure.

## Migrations

Queue an existing script with an explicit target:

```bash
./queue-migration.sh packages/common/flea.sh common
./queue-migration.sh configs/common/configure-printers.sh asus
./queue-migration.sh configs/lenovo/thinkpad-boot-screen.sh lenovo
```

Targets are `lenovo`, `asus`, or `common` (both). Shared scripts may target either
laptop or both; laptop-specific scripts may only target their own laptop. Paths
may be absolute or repository-relative and must name a `.sh` file directly inside
one of the package/config directories above. Queue prerequisites explicitly.

Each queue entry is a relative symlink mirroring the source path, such as
`migrations/asus/packages/common/flea.sh`. `common` creates an independent link
for each laptop. Identical links are a no-op; conflicting entries are rejected.
Links run the source script's current contents, not a saved version.
Both the queue command and the apply command check script paths and laptop scopes
using `scripts/paths.sh`; the queue command also checks repository containment and
conflicting entries, and the apply command validates link types before running any
migrations.

Commit and push queued links, then pull and run `./apply-migrations.sh` on the
target laptop. Each successful script is counted and its link removed. The first
execution or removal failure stops the run with a nonzero exit status; failed and
unexecuted links remain for retry. Invalid or broken links are rejected and retained.
Success is determined by exit status, not whether stderr is empty.

A script containing a `# install: once` line, such as a removal or a handover,
only migrates existing laptops. Bootstrap skips it, and the run that consumes its
last queued link deletes the script and records the deletion with the links.

Applying migrations automatically commits and pushes the tracked links removed
during that run, including when a later migration fails. Unrelated staged changes
are preserved. Empty queues perform no Git operations. A commit or push failure
makes the command fail and requires manual recovery. `./update.sh` includes this
behavior and may request authentication or sudo access while applying scripts.

## Brave popup windows

`packages/common/wl-relabel.sh` installs the tested wl-relabel version with Cargo.
YADM owns `~/bin/browser/brave`, the local `brave-browser.desktop` entry,
`~/.config/wl-relabel/rules.toml`, and the Hyprland popup rule. The desktop
entry launches Brave through wl-relabel. Pull YADM and apply the package
migration, then fully quit and reopen Brave to start it through the proxy.

## Hex dictation

`packages/common/hex.sh` installs Hex with Orukeet in French (about 739 MB
for the model). `packages/common/remove-superwhisper.sh` separately disables
and uninstalls Superwhisper once Hex is ready. Its history, settings, and
models remain on disk.

YADM tracks the complete Hex configuration in `~/.local/share/hex/settings.json`,
including vocabulary, microphone selection and paths. It also tracks the Omarchy
backend adapter and the F9/mouse dictation wrapper. Hold F9 or the mouse
button to dictate, or double-tap F9 for hands-free dictation and press F9
again to finish. Both modes submit the text in ChatGPT and add a trailing space elsewhere.
Press either Ctrl key after recording starts to paste into ChatGPT without sending.
A Ctrl key already held when dictation starts leaves automatic submission enabled.
Escape cancels a recording. F8 is unbound.
You can start another recording while Hex transcribes the previous one. The
wrapper delivers the results in recording order. If focus has moved, it copies
the text to the clipboard and shows a notification for manual paste.

## Validation

`update.sh` and `bootstrap.sh` set `core.hooksPath` so `.githooks/pre-commit`
runs the checks before each commit; the migration runner's own commits skip it.
Run `./scripts/check.sh` to check Bash syntax, ShellCheck, shfmt formatting, and
staged/unstaged Git diffs. ShellCheck and shfmt must be installed. The command
checks the root scripts, shared scripts, and package/configuration fragments,
validates both laptops' migration links, and parses the Maison CUPS filter,
without executing installers or migrations. It does not modify files.
