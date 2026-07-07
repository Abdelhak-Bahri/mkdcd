# mkdcd - build from source (there is nothing to compile; it's a POSIX script)
#
#   make install                 install to ~/.local (no root needed)
#   sudo make install PREFIX=/usr/local   system-wide install
#   make uninstall
#   make check                   run the test suite

PREFIX  ?= $(HOME)/.local
BINDIR  ?= $(PREFIX)/bin
DATADIR ?= $(PREFIX)/share/mkdcd

.PHONY: all install uninstall check help

all: help

help:
	@echo "mkdcd - tiny mkdir+cd shortcut"
	@echo ""
	@echo "  make install    -> $(BINDIR)/mkdcd"
	@echo "  make uninstall"
	@echo "  make check      -> run tests"
	@echo ""
	@echo "Then enable the cd part by adding to your shell rc:"
	@echo '  eval "$$(mkdcd init bash)"    # bash/zsh'
	@echo '  mkdcd init fish | source      # fish'

install:
	@mkdir -p "$(BINDIR)" "$(DATADIR)"
	@install -m 0755 bin/mkdcd "$(BINDIR)/mkdcd"
	@install -m 0644 mkdcd.sh mkdcd.fish "$(DATADIR)/"
	@echo "installed $(BINDIR)/mkdcd"
	@echo ""
	@echo "Add shell integration so 'cd' works:"
	@echo '  echo '\''eval "$$(mkdcd init bash)"'\'' >> ~/.bashrc'
	@echo '  echo '\''eval "$$(mkdcd init zsh)"'\''  >> ~/.zshrc'
	@echo '  echo '\''mkdcd init fish | source'\''   >> ~/.config/fish/config.fish'
	@case ":$$PATH:" in *":$(BINDIR):"*) ;; *) \
	  echo ""; echo "NOTE: $(BINDIR) is not on your PATH." ;; esac

uninstall:
	@rm -f "$(BINDIR)/mkdcd"
	@rm -rf "$(DATADIR)"
	@echo "removed $(BINDIR)/mkdcd"

check:
	@sh test/test.sh
