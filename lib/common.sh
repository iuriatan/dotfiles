# shellcheck shell=bash
# Shared helpers for `deploy` and `bin/dotfiles`.
# Kept compatible with bash 3.2 (macOS /bin/bash): no associative arrays, no mapfile.

c_dim=$'\e[2m'; c_red=$'\e[31m'; c_grn=$'\e[32m'; c_ylw=$'\e[33m'; c_bld=$'\e[1m'; c_rst=$'\e[0m'

info() { printf '%s==>%s %s\n' "$c_bld" "$c_rst" "$*"; }
ok()   { printf '  %s✓%s %s\n' "$c_grn" "$c_rst" "$*"; }
warn() { printf '  %s!%s %s\n' "$c_ylw" "$c_rst" "$*" >&2; }
err()  { printf '%serror:%s %s\n' "$c_red" "$c_rst" "$*" >&2; }
die()  { err "$*"; exit 1; }

# resolve_dir PATH → physical directory containing PATH (following symlinks)
resolve_dir() {
	local p=$1 t
	while [ -L "$p" ]; do
		t=$(readlink "$p")
		case $t in /*) p=$t ;; *) p=$(dirname "$p")/$t ;; esac
	done
	(cd "$(dirname "$p")" && pwd -P)
}

# ask VAR "Prompt" "default" [secret]
# Empty input accepts the default.
ask() {
	local __var=$1 __prompt=$2 __def=$3 __secret=${4:-} __ans
	if [ -n "$__secret" ]; then
		local __hint=""
		[ -n "$__def" ] && __hint=" [keep current]"
		read -r -s -p "$__prompt$__hint: " __ans
		echo
	else
		read -r -p "$__prompt [$__def]: " __ans
	fi
	[ -z "$__ans" ] && __ans=$__def
	printf -v "$__var" '%s' "$__ans"
}

# confirm "Question" → 0 on yes (default yes)
confirm() {
	local a
	read -r -p "$1 [Y/n] " a
	case $a in [nN]*) return 1 ;; esac
	return 0
}

load_env() {
	# shellcheck disable=SC1091
	[ -r "$DOTFILES_DIR/.env" ] && . "$DOTFILES_DIR/.env"
	return 0
}

# ---------------------------------------------------------------- packages --
# Tool file format (system_tools, user_tools): one package per line
#   <name> [bin:<binary>|-] [brew:<pkg>|-] [pacman:<pkg>|-] [yay:<pkg>|-] [nix:<pkg>|-] [optional]
# bin:-   the package has no binary, query the package manager instead
# <pm>:-  not available through that package manager
# optional  unchecked by default in `deploy`

detect_pm() {
	PM=${DOTFILES_PM:-}
	[ -n "$PM" ] && return 0
	case "$(uname -s)" in
		Darwin) command -v brew >/dev/null 2>&1 && PM=brew ;;
		Linux)
			if command -v yay >/dev/null 2>&1; then PM=yay
			elif command -v pacman >/dev/null 2>&1; then PM=pacman
			fi ;;
	esac
	[ -z "$PM" ] && command -v nix >/dev/null 2>&1 && PM=nix
	[ -n "$PM" ]
}

# tools_lines FILE... → normalized tool lines (comments and blanks removed)
tools_lines() {
	local f
	for f in "$@"; do
		[ -r "$f" ] || continue
		sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e 's/^[[:space:]]*//' "$f" | grep -v '^$'
	done
	return 0
}

tool_name() { set -- $1; echo "$1"; }

# tool_opt "line" key → value of key:value, empty if absent
tool_opt() {
	local w
	for w in $1; do
		case $w in "$2":*) echo "${w#*:}"; return 0 ;; esac
	done
}

tool_has_flag() {
	local w
	for w in $1; do [ "$w" = "$2" ] && return 0; done
	return 1
}

# package name for the current package manager ("-" = unavailable)
tool_pkg() {
	local p
	p=$(tool_opt "$1" "$PM")
	# yay installs pacman repo packages too; fall back to the pacman name
	[ -z "$p" ] && [ "$PM" = yay ] && p=$(tool_opt "$1" pacman) && [ "$p" = "-" ] && p=""
	[ -z "$p" ] && p=$(tool_name "$1")
	echo "$p"
}

tool_bin() {
	local b
	b=$(tool_opt "$1" bin)
	[ -z "$b" ] && b=$(tool_name "$1")
	echo "$b"
}

tool_installed() {
	local b p
	b=$(tool_bin "$1")
	if [ "$b" != "-" ]; then
		command -v "$b" >/dev/null 2>&1
		return
	fi
	p=$(tool_pkg "$1")
	[ "$p" = "-" ] && return 1
	case $PM in
		brew) brew list "$p" >/dev/null 2>&1 ;;
		pacman | yay) pacman -Qq "$p" >/dev/null 2>&1 ;;
		nix) nix profile list 2>/dev/null | grep -Eq "[.#]$p([^[:alnum:]_-]|$)" ;;
		*) return 1 ;;
	esac
}

# install_pkgs PKG... (names already mapped for $PM)
install_pkgs() {
	[ $# -eq 0 ] && return 0
	info "Installing with $PM: $*"
	case $PM in
		brew) brew install "$@" ;;
		yay) yay -S --needed "$@" ;;
		pacman) sudo pacman -S --needed "$@" ;;
		nix)
			local p rc=0
			for p in "$@"; do
				NIXPKGS_ALLOW_UNFREE=1 nix profile install --impure "nixpkgs#$p" || rc=1
			done
			return $rc ;;
		*) err "no supported package manager (brew, yay, pacman, nix) found"; return 1 ;;
	esac
}

# install_tool_lines "line"... → install those missing, mapping names for $PM
install_tool_lines() {
	local line p pkgs=()
	for line in "$@"; do
		tool_installed "$line" && continue
		p=$(tool_pkg "$line")
		if [ "$p" = "-" ]; then
			warn "$(tool_name "$line"): not available via $PM, install it manually"
			continue
		fi
		pkgs+=("$p")
	done
	[ ${#pkgs[@]} -eq 0 ] && { ok "nothing to install"; return 0; }
	install_pkgs "${pkgs[@]}"
}

# applicable_tools FILE... → tool lines relevant to $PM (drops `<pm>:-` entries
# that are not installed, e.g. Linux-only notify-send on macOS)
applicable_tools() {
	local line
	while IFS= read -r line; do
		if [ -n "${PM:-}" ] && [ "$(tool_pkg "$line")" = "-" ] && ! tool_installed "$line"; then
			continue
		fi
		echo "$line"
	done < <(tools_lines "$@")
}
