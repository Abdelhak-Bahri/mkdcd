#!/bin/sh
# mkdcd one-line installer.
#
#   curl -fsSL https://raw.githubusercontent.com/Abdelhak-Bahri/mkdcd/main/install.sh | sh
#
# Installs the mkdcd binary to ~/.local/bin (override with MKDCD_PREFIX) and
# prints the shell-integration line to add to your rc file. No root required.

set -eu

REPO="${MKDCD_REPO:-Abdelhak-Bahri/mkdcd}"
BRANCH="${MKDCD_BRANCH:-main}"
PREFIX="${MKDCD_PREFIX:-$HOME/.local}"
BINDIR="$PREFIX/bin"
RAW="https://raw.githubusercontent.com/$REPO/$BRANCH/bin/mkdcd"

say() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarn:\033[0m %s\n' "$*" >&2; }

fetch() {
	if command -v curl >/dev/null 2>&1; then
		curl -fsSL "$1"
	elif command -v wget >/dev/null 2>&1; then
		wget -qO- "$1"
	else
		echo "need curl or wget" >&2
		exit 1
	fi
}

mkdir -p "$BINDIR"
say "installing mkdcd to $BINDIR/mkdcd"
fetch "$RAW" >"$BINDIR/mkdcd"
chmod 0755 "$BINDIR/mkdcd"

case ":$PATH:" in
	*":$BINDIR:"*) ;;
	*) warn "$BINDIR is not on your PATH; add it: export PATH=\"$BINDIR:\$PATH\"" ;;
esac

say "done. Enable the cd part by adding shell integration:"
cat <<EOF

  bash:  echo 'eval "\$(mkdcd init bash)"' >> ~/.bashrc
  zsh:   echo 'eval "\$(mkdcd init zsh)"'  >> ~/.zshrc
  fish:  echo 'mkdcd init fish | source'   >> ~/.config/fish/config.fish

Then restart your shell (or 'source' the rc file) and try:  mkdcd demo/a/b
EOF
