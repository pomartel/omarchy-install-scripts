# Repository guidelines

Personal Omarchy setup for `lenovo` and `asus`. Keep code simple and preserve the
layout. Usage and migration behavior are in [README.md](README.md); keep the
runner (`scripts/runner.sh`, `scripts/paths.sh`) consistent with it.

## Migrations

- Before queuing a new or changed package/config script, check what each
  target laptop still needs. Unless the user asks otherwise, queue it only
  on laptops that need the change. Use `common` when both need it.
- Skip migrations for changes that only affect future installations. For
  example, if all repositories added to `clone-git-projects.sh` are already
  cloned at the expected paths with the correct origins, update the script
  without queuing it. Refactoring, formatting and comments also need no migration.
- Queue prerequisites explicitly, in the same commit as the change.
- Mark a script that only moves existing laptops to a new state (removal,
  handover) with `# install: once`. Do not create one that would have no effect,
  for example when that state is already applied on every target laptop.

## Bash conventions

Fragments are sourced and inherit strict mode, variables, functions, and traps.

- Keep scripts as short and straightforward as possible. Handle expected
  cases; avoid defensive code for unlikely edge cases and unnecessary abstractions.
- One concern per script; functions only for reused logic, unset after use.
- Use `return` for early exits, restore the working directory, and never replace
  the runner's traps or disable `errexit` with conditional sourcing.
- Return nonzero when required work is incomplete (missing authentication or
  prerequisite). If only an external prerequisite outside Install is not ready,
  call `install_defer "message"` then `return`.
- Use direct Omarchy commands (`omarchy-pkg-add`, `omarchy-plugin-add`), not the
  `omarchy` dispatcher, wrappers, or package caches.
- Except for bootstrap, keep scripts idempotent. Keep guards for data
  preservation, duplicates, authentication, toggles, and prerequisites—not for
  speed or silence. Keep useful output and errors visible.
- Check YADM ownership before writing configuration; never duplicate or overwrite
  it. Prefer package defaults over added scripts or overrides.
- Do not add or broaden destructive operations without explicit instruction.

## Validation and delivery

- Run `./scripts/check.sh` (needs ShellCheck and shfmt). Never execute
  installation entry points or `update.sh` for testing; add no test suite unless asked.
- Commit and push, including queued or consumed links, and give the GitHub commit link.
