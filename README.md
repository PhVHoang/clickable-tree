# ctree

`ctree` is a small, dependency-free C program that prints a directory tree and,
in an interactive terminal, lets you inspect and enter directories with a
keyboard or mouse. It builds on macOS and Linux with a C compiler and `make`.

![ctree search, scrollable preview, and shell navigation demo](docs/assets/ctree-demo.gif)

See [how ctree works and its terminal requirements](docs/how-it-works.md) and
the [development guide](docs/development.md) for implementation details.

## Install

### Homebrew on macOS

```sh
brew install PhVHoang/tap/ctree
```

To let `ctree` change your current directory, add the matching line to your
shell startup file and open a new shell:

- Zsh (`~/.zshrc`): `source "$(brew --prefix)/share/ctree/ctree.zsh"`
- Bash (`~/.bashrc`): `source "$(brew --prefix)/share/ctree/ctree.bash"`
- Fish (`~/.config/fish/config.fish`): `source (brew --prefix)/share/ctree/ctree.fish`

### Build from source

```sh
make
make test
make install PREFIX="$HOME/.local"
```

Put `$HOME/.local/bin` on `PATH`, then source the installed shell function in
your shell's startup file. This function is required because a child process
cannot change the working directory of its parent shell.

**Bash** (`~/.bashrc`):

```bash
source "$HOME/.local/share/ctree/ctree.bash"
```

**Zsh** (`~/.zshrc`):

```zsh
source "$HOME/.local/share/ctree/ctree.zsh"
```

**Fish** (`~/.config/fish/config.fish`):

```fish
source "$HOME/.local/share/ctree/ctree.fish"
```

Open a new shell, or source the startup file, then run `ctree`.

## Usage

```sh
ctree                     # current directory, interactive on a terminal
ctree -a -L 2 ~/Projects  # hidden files and a two-level limit
ctree -d --dirsfirst      # directories only
ctree --keyboard-only .   # interactive, with no mouse reporting
ctree --plain .            # static output in terminal scrollback
ctree -L 3 . > tree.txt   # static output when redirected
```

Use `j`/`k` or Up/Down to select a directory. Press Space or Right to see its
direct children in a floating box. Press Enter to change the shell directory.
Esc or Left closes the box; pressing Space or Right again also toggles it off.
Page Up/Down moves five rows in the tree, or scrolls the preview when it is
open. Press `q`, Ctrl-C, or Ctrl-Z to exit. The box does not open files.

Press `/` to search names in the displayed tree. ASCII matches are case-insensitive
and update as you type. Enter keeps the selected match; Esc restores the
previous selection. After searching, `n` and `N` jump to the next and previous
matches, wrapping around the tree. Search respects the current tree options.

With a mouse, one click previews a directory and a second click on that same
directory within 450 ms changes the shell directory. The wheel moves five rows
in the tree, or scrolls the preview when the pointer is over it.

Supported tree-style options are `-a`, `-d`, `-L N`, `-I PATTERN`, `-P PATTERN`,
`-f`, `-p`, `-s`, `-h`, `-t`, `-r`, `-i`, `-F`, `-n`, `--dirsfirst`, and
`--noreport`. `--help` lists them. Options must precede directory arguments.
Multiple roots are accepted. Patterns use shell glob syntax, so quote them to
prevent your shell from expanding them.
