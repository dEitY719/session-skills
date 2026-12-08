#!/usr/bin/env bash
set -eu
repo_dir=$(cd -- "$(dirname -- "$0")/.." && pwd)
script="$repo_dir/skills/worktree-audit/lib/preflight.sh"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/checkout with space"
repo="$tmp/checkout with space"
git -C "$repo" init -q
git -C "$repo" config user.name test
git -C "$repo" config user.email test@example.invalid
printf 'original\n' > "$repo/tracked"
git -C "$repo" add tracked
git -C "$repo" commit -qm initial
bash "$script" "$repo" >/dev/null
printf 'changed\n' > "$repo/tracked"
bash "$script" "$repo" >/dev/null
git -C "$repo" add tracked
before=$(git -C "$repo" status --porcelain=v1)
if bash "$script" "$repo" >/dev/null 2>&1; then echo 'staged changes passed' >&2; exit 1; fi
[ "$before" = "$(git -C "$repo" status --porcelain=v1)" ]
git -C "$repo" restore --staged tracked
gitdir=$(git -C "$repo" rev-parse --absolute-git-dir)
touch "$gitdir/MERGE_HEAD"
if bash "$script" "$repo" >/dev/null 2>&1; then echo 'merge passed' >&2; exit 1; fi
rm "$gitdir/MERGE_HEAD"
git -C "$repo" checkout -q --detach
if bash "$script" "$repo" >/dev/null 2>&1; then echo 'detached HEAD passed' >&2; exit 1; fi
printf 'worktree-audit local preflight: ok\n'
