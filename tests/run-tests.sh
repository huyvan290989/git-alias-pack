#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0

record_failure() {
    printf 'not ok: %s\n' "$1" >&2
    failures=$((failures + 1))
}

record_pass() {
    printf 'ok: %s\n' "$1"
}

check_file() {
    local path="$1"
    if [[ -f "$path" ]]; then
        record_pass "exists $path"
    else
        record_failure "missing $path"
    fi
}

check_file "$repo_root/README.md"
check_file "$repo_root/.gitconfig"
check_file "$repo_root/aliases.json"
check_file "$repo_root/gitconfig/aliases.gitconfig"
check_file "$repo_root/bin/git-guard-push"

if bash -n "$repo_root/bin/git-guard-push"; then
    record_pass "guard syntax"
else
    record_failure "guard syntax"
fi

python3 - "$repo_root/aliases.json" <<'PY'
import json
import sys

path = sys.argv[1]
with open(path, encoding="utf-8") as handle:
    data = json.load(handle)

assert data["schema"] == 1
assert "push-safe" in data["aliases"]
assert data["guard"]["protected"]
print("ok: aliases json")
PY

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

git -C "$tmp_dir" init -q
git -C "$tmp_dir" checkout -q -B main

set +e
(
    cd "$tmp_dir"
    GIT_GUARD_DRY_RUN=1 "$repo_root/bin/git-guard-push" --force
) >"$tmp_dir/out" 2>"$tmp_dir/err"
status=$?
set -e

if [[ "$status" -eq 3 ]]; then
    record_pass "protected branch rejected"
else
    record_failure "protected branch status ${status}"
fi

if grep -q 'refusing --force' "$tmp_dir/err"; then
    record_pass "protected branch message"
else
    record_failure "protected branch message"
fi

git -C "$tmp_dir" checkout -q -B feature

if output="$(cd "$tmp_dir" && GIT_GUARD_DRY_RUN=1 "$repo_root/bin/git-guard-push" --force 2>&1)"; then
    if [[ "$output" == *"--force-with-lease"* ]]; then
        record_pass "feature branch rewritten"
    else
        record_failure "feature branch rewrite"
    fi
else
    record_failure "feature branch dry run"
fi

if (( failures > 0 )); then
    printf '%d test(s) failed\n' "$failures" >&2
    exit 1
fi

printf 'all tests passed\n'
