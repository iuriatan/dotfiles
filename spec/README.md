# Dotfiles 2

This is about assembling CLI tools to build a custom command line interface in
macOS and Linux. The main configuration files (.zprofile, .zshrc, .tigrc,
.vimrc, .CLAUDE) should be versioned using git (in
`$DOTFILES_DIR/config_files`), symbolic linked in the user home, and updated on
`dotfiles update` command. The update command must also check for the symlinks
existence.

In Linux, it should support at least pacman and yay as package managers.
In MacOS, homebrew.
In Linux and MacOS it should support Nix and DevEnv.

`dotfiles ps1` should rebuild PS1 definition from the ps1.spec file
`dotfiles deps` should check for and install missing dependencies

## Configuration

```bash
DOTFILES_DIR=$HOME/.dotfiles
ANTHROPIC_KEY
```

A user tools file should be considered in `$DOTFILES_DIR/user_tools` and a list
of PS1 modules in `$DOTFILES_DIR/ps1.spec`. The prompt string names listed
should index module definition in `$DOTFILES_DIR/ps1_modules`. 

User fuctions should be sourced in all interactive sessions. They should live as
idependent files in `$DOTFILES_DIR/functions` sourced by the shell profile.

## Installation

The repo should feature a `deploy` command at the root. That command should:

1. request definition of all the required variables (presenting the default
   values to be accepted after an empty input);
1. present the total list of dependencies including the system requirements
   (like zsh, git, claude) and user tools from the `user_tools` files, with a
   checkbox for each and accepting possible additions;
1. install all tools using the package manager available;
1. backup existing dotfiles (if they exist and are not empty);
1. link dotfiles configuration files with symlinks at the home dir;
1. source the new, just installed files;

## Features

### PS1 modules

The PS1 modules file (`$DOTFILES_DIR/ps1.spec`) should specify the modules
building the PS1 definition and optionally a color spec in
`<module_name>:<r;g;b>` format.

* `hostname`
* `current_dir_2_levels_up`: should show the last 2 directory names and show
  `...` to inform there are other parent directories 
* `current_dir_complete`: show the complete path from `~` ($HOME)
* `last_command_result`: show the last command exit status whenever it's
  different from 0. e.g. `$(4)`
* `git_branch`: show the current git branch, if in a git controlled tree
* `git_status`: show the number of added, modified or removed files
* `current_time`: show the current time in `hh:mm:ss` format
* `current_datetime`: show the current time and date in ISO 8601 basic UTC
  format e.g. `20261130T141300Z`

### Command interpretation

A line with the current datetime (ISO8601 Extended format) should be print after
each command.

A successful `cd` command should generate an automatic `ls`.

### randpass

A function `randpass` to generate random strings, defaulting to aplhanumeric
charset, with flags to use complete (with symbols) or numeric-only charsets. It
should be called with the number of characters expected, e.g.:

```bash
randpass 16
randpass 24 --with-symbols
randpass 8 --only-numbers
```

### timer

A timer function that prints a given warning (in terminal or GUI) after a period
of time, e.g.:

```bash
timer 15m "check-in in your work"
timer 1h "wake up your child"
timer 2d "check the drying fruits"
```

### context-free chatbot session

Issuing `llm` should start a session in claude with no extra-content.

### completion suggestion

It should always suggest an auto completion with the last issued command that
started just like the current typing. The suggestion should be shown in a faded
color and be accepted with \t or right-arrow.

up/down arrow should cycle through all the history *starting with* and then
*containing* that string.



