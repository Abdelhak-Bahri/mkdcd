# mkdcd

**`mkdir` + `cd` in one tiny command.** Create a directory (recursively when the
path is nested) and step into it — no more `mkdir foo && cd foo`.

```console
$ mkdcd projects/app/src
created projects/app/src
$ pwd
/home/you/projects/app/src
```

- Tiny: one POSIX `sh` script, **no compilation, no dependencies**.
- Cross-platform: Linux + macOS, works in bash, zsh, and fish.
- Recursive by default; choose to land on the **leaf** or the newly-created **root**.

---

## How it works (the one thing to know)

A program can't change *your shell's* current directory — only the shell can.
So `mkdcd` comes in two parts:

1. a **binary** (`mkdcd`) that does the `mkdir -p` and prints the target path, and
2. a **shell function** that runs the binary and `cd`s into whatever it printed.

You install the binary once, then add **one line** to your shell rc to enable the
`cd` part. Without that line, `mkdcd` still creates the directory and prints its
path — it just won't move your shell.

---

## Install

### Homebrew (macOS / Linux)

```sh
brew install Abdelhak-Bahri/tap/mkdcd
# or, from the formula in this repo:
brew install --formula ./Formula/mkdcd.rb
```

### npm

```sh
npm install -g mkdcd
```

### Debian / Ubuntu (apt / .deb)

```sh
# grab the .deb from Releases, then:
sudo apt install ./mkdcd_0.1.0_all.deb
# (build one yourself with: nfpm package -p deb  — see "Build a package" below)
```

### curl one-liner

```sh
curl -fsSL https://raw.githubusercontent.com/Abdelhak-Bahri/mkdcd/main/install.sh | sh
```

### Build from source

There's nothing to compile — it's a script. Just install it:

```sh
git clone https://github.com/Abdelhak-Bahri/mkdcd
cd mkdcd
make install                       # -> ~/.local/bin/mkdcd  (no root)
sudo make install PREFIX=/usr/local  # system-wide
```

---

## Enable the `cd` (shell integration)

Add the matching line to your shell config, then restart your shell:

```sh
# bash  (~/.bashrc)
eval "$(mkdcd init bash)"

# zsh   (~/.zshrc)
eval "$(mkdcd init zsh)"

# fish  (~/.config/fish/config.fish)
mkdcd init fish | source
```

(Or `source` the shipped `mkdcd.sh` / `mkdcd.fish` files directly.)

---

## Usage

```
mkdcd [OPTIONS] <dir>
mkdcd init <bash|zsh|fish|posix>
```

| Option           | Meaning                                                        |
| ---------------- | ------------------------------------------------------------- |
| `-l, --leaf`     | cd into the deepest created directory *(default)*             |
| `-r, --root`     | cd into the shallowest **newly-created** directory            |
| `-q, --quiet`    | suppress the "created" message                                |
| `-h, --help`     | show help                                                     |
| `-v, --version`  | show version                                                  |

### Examples

```sh
mkdcd app                 # create ./app, cd into it
mkdcd a/b/c               # create a/b/c, cd into a/b/c        (leaf)
mkdcd -r a/b/c            # create a/b/c, cd into 'a'          (new root)
mkdcd "logs $(date +%F)"  # spaces are fine when quoted
```

**Leaf vs. root:** for `mkdcd a/b/c` where `a` already exists but `b` and `c` are
new, `--leaf` lands you in `a/b/c`, while `--root` lands you in `a/b` (the topmost
directory this command actually created).

---

## Build a package (maintainers)

Uses [nfpm](https://nfpm.goreleaser.com/) to build `.deb` and `.rpm` from the
same config:

```sh
nfpm package -f nfpm.yaml -p deb   # -> mkdcd_0.1.0_all.deb
nfpm package -f nfpm.yaml -p rpm
```

## Test

```sh
make check      # or: sh test/test.sh
```

## Uninstall

```sh
make uninstall              # if installed via make
npm uninstall -g mkdcd      # if installed via npm
brew uninstall mkdcd        # if installed via brew
rm ~/.local/bin/mkdcd       # if installed via curl
```

Then remove the `mkdcd init …` line from your shell rc.

## License

MIT — see [LICENSE](LICENSE).
