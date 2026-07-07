#!/bin/sh
# Smoke tests for mkdcd. Run: sh test/test.sh  (or: make check)
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
MKDCD="$here/bin/mkdcd"
tmp=$(mktemp -d 2>/dev/null || mktemp -d -t mkdcd)
trap 'rm -rf "$tmp"' EXIT INT TERM

pass=0
fail=0

ok() { pass=$((pass + 1)); printf 'ok   - %s\n' "$1"; }
no() {
	fail=$((fail + 1))
	printf 'FAIL - %s\n' "$1" >&2
	[ $# -gt 1 ] && printf '       %s\n' "$2" >&2
}

# 1. leaf mode creates nested dirs and prints the full path
out=$("$MKDCD" -q "$tmp/a/b/c")
if [ "$out" = "$tmp/a/b/c" ] && [ -d "$tmp/a/b/c" ]; then
	ok "leaf: creates nested dir, prints leaf"
else
	no "leaf: creates nested dir, prints leaf" "got '$out'"
fi

# 2. root mode prints the shallowest newly-created dir
#    (a exists now; x is brand new, so root should be .../x)
out=$("$MKDCD" -q -r "$tmp/x/y/z")
if [ "$out" = "$tmp/x" ] && [ -d "$tmp/x/y/z" ]; then
	ok "root: prints shallowest newly-created dir"
else
	no "root: prints shallowest newly-created dir" "got '$out'"
fi

# 3. root mode with an existing prefix picks the first NEW component
mkdir -p "$tmp/pre"
out=$("$MKDCD" -q -r "$tmp/pre/new1/new2")
if [ "$out" = "$tmp/pre/new1" ]; then
	ok "root: skips existing prefix"
else
	no "root: skips existing prefix" "got '$out'"
fi

# 4. missing argument -> exit 1
if "$MKDCD" >/dev/null 2>&1; then
	no "missing arg exits non-zero"
else
	[ $? -eq 1 ] && ok "missing arg exits 1" || no "missing arg exits 1"
fi

# 5. unknown option -> exit 1
if "$MKDCD" --nope x >/dev/null 2>&1; then
	no "unknown option exits non-zero"
else
	ok "unknown option exits non-zero"
fi

# 6. --help / --version exit 0 and print something
"$MKDCD" --help >/dev/null 2>&1 && ok "--help exits 0" || no "--help exits 0"
v=$("$MKDCD" --version 2>&1) && [ -n "$v" ] && ok "--version prints" || no "--version prints"

# 7. init emits a non-empty function for each shell
for sh_name in bash zsh fish posix; do
	out=$("$MKDCD" init "$sh_name" 2>/dev/null)
	if [ -n "$out" ]; then
		ok "init $sh_name emits code"
	else
		no "init $sh_name emits code"
	fi
done

# 8. init with unknown shell -> exit 1
if "$MKDCD" init tcsh >/dev/null 2>&1; then
	no "init unknown shell exits non-zero"
else
	ok "init unknown shell exits non-zero"
fi

# 9. paths with spaces
out=$("$MKDCD" -q "$tmp/with space/inner")
if [ "$out" = "$tmp/with space/inner" ] && [ -d "$tmp/with space/inner" ]; then
	ok "handles spaces in path"
else
	no "handles spaces in path" "got '$out'"
fi

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
