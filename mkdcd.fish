# mkdcd shell integration (fish)
#
# Install by copying into your fish functions dir, or add to config.fish:
#     mkdcd init fish | source
#
# This file is equivalent to that init output.

function mkdcd
	switch "$argv[1]"
		case init -h --help -v --version
			command mkdcd $argv
			return $status
	end
	set -l __mkdcd_dir (command mkdcd $argv)
	or return $status
	test -n "$__mkdcd_dir"; and cd "$__mkdcd_dir"
end
