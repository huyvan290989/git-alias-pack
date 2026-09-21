# git-alias-pack

A small collection of git aliases and a push guard intended for inclusion from a personal `.gitconfig`. The design favours predictable behaviour over convenience: aliases stay short, and force pushes are either rejected or narrowed before git receives them.

## Motivation

Long-form git invocations are easy to mistype. The alias pack records a few common read-only commands and two workflow helpers. The guard addresses a separate risk: accidental `--force` on branches that other people use.

## Behaviour notes

- `st`, `lg`, `co`, and `br` are read-only shortcuts.
- `undo` runs `git reset --soft HEAD~1`, so the last commit returns to the index.
- `wip` stages all changes and creates a commit with the message `wip`.
- `push-safe` delegates to `bin/git-guard-push`.
- The guard rejects `-f` and `--force` on `main`, `master`, and `release/*`.
- Outside protected branches, `--force` is rewritten to `--force-with-lease`.
- `GIT_GUARD_PROTECTED` replaces the default protected pattern list.
- `GIT_GUARD_DRY_RUN=1` prints the rewritten command and exits without pushing.
- `wip` does not push; it only creates a local commit.
- `undo` leaves the working tree untouched.
- The guard exits with status 2 on a detached HEAD.
- A protected-branch rejection exits with status 3.
- `--force-with-lease` is passed through unchanged.
- Patterns are split on whitespace; spaces inside a pattern are not supported.

## Usage

Place the alias file where the include can find it, then add the include block to the global config:

```sh
mkdir -p ~/.config/git
cp gitconfig/aliases.gitconfig ~/.config/git/alias-pack.gitconfig
echo '[include]' >> ~/.gitconfig
echo 'path = ~/.config/git/alias-pack.gitconfig' >> ~/.gitconfig
```

The guard must be on `PATH`, or the `push-safe` alias must be changed to an absolute path. A direct dry run looks like this:

```sh
GIT_GUARD_DRY_RUN=1 bin/git-guard-push --force
```

This prints the rewritten command without contacting a remote.

## Caveats

The guard is a local convenience, not an access control. Server-side branch protection remains necessary. The alias pack assumes bash for the guard and leaves unrelated git configuration untouched.

## Tests

```sh
bash tests/run-tests.sh
```
