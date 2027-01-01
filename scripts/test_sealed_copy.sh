#!/usr/bin/env sh
# An encrypted copy opens, and a changed one does not. Needs no Docker.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
. "$here/sealed_copy.sh"

fail() { echo "FAIL: $1" >&2; exit 1; }
make_copy() { rm -rf copy opened; mkdir copy opened; echo "secret rows" > copy/studio.dump; echo "abc" > copy/key.name; seal_folder copy; }
refuses() { if open_folder copy opened 2> /dev/null; then fail "$1"; fi; [ -z "$(ls opened)" ] || fail "$1: wrote files"; }

make_copy
[ ! -e copy/studio.dump ] || fail "a plain file stays"
if grep -rq "secret rows" copy; then fail "the text is readable"; fi
open_folder copy opened
[ "$(cat opened/studio.dump)" = "secret rows" ] && [ "$(cat opened/key.name)" = "abc" ] || fail "other content"

make_copy; printf x >> copy/studio.dump.enc; refuses "a changed file"
make_copy; rm copy/key.name.enc; refuses "a missing file"
make_copy; sed -i '$d' copy/sums; refuses "a shorter list"
make_copy; cp "$SEAL_KEY" other; openssl rand -hex 32 > "$SEAL_KEY"; refuses "another key"
make_copy; rm "$SEAL_KEY"; refuses "no key"

make_copy
mkdir -p backups/mine
for name in 2026-01-01-000000 2026-12-31-000000; do cp -r copy "backups/$name"; done
touch -d "40 days ago" backups/2026-01-01-000000 backups/mine
drop_old_copies 0 > /dev/null; [ -d backups/2026-01-01-000000 ] || fail "0 days deletes"
folder=mine; drop_old_copies 30 > /dev/null; [ "$folder" = mine ] || fail "the name of the new copy is lost"
[ ! -d backups/2026-01-01-000000 ] || fail "the old copy stays"
[ -d backups/2026-12-31-000000 ] && [ -d backups/mine ] || fail "too much is deleted"
echo "sealed copies: ok"
