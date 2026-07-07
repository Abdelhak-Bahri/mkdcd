# mkdcd shell integration (bash / zsh / POSIX)
#
# Source this file to get the `mkdcd` shell function, which runs the mkdcd
# binary and cd's into the directory it prints. This is equivalent to:
#     eval "$(mkdcd init bash)"
#
# Add to ~/.bashrc or ~/.zshrc:
#     source /path/to/mkdcd.sh

mkdcd() {
	case "${1:-}" in
		init | -h | --help | -v | --version)
			command mkdcd "$@"
			return $?
			;;
	esac
	__mkdcd_dir=$(command mkdcd "$@") || return $?
	[ -n "$__mkdcd_dir" ] && cd -- "$__mkdcd_dir"
}
