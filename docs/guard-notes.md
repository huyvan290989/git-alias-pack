# Guard notes

The guard sits between the `push-safe` alias and `git push`. It does not inspect commits; it only classifies the requested push flags and the current branch.

## Protected branches

- Default patterns are `main`, `master`, and `release/*`.
- `GIT_GUARD_PROTECTED` replaces the default list. It is split on whitespace, so patterns cannot contain spaces.
- A protected branch rejects `-f` and `--force` with exit status 3.

## Non-protected branches

- A bare `--force` is rewritten to `--force-with-lease` before git runs.
- `--force-with-lease` is passed through unchanged.
- A detached HEAD exits with status 2 because the branch name is unknown.

## Dry runs

`GIT_GUARD_DRY_RUN=1` prints the command that would run. It is useful in tests and during alias review.

## Limits

The guard is local. It cannot replace server-side branch protection, and it does not validate remote names or refspecs.
