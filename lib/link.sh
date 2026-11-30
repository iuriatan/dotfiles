# shellcheck shell=bash
# Symlink map: <source relative to $DOTFILES_DIR>:<target relative to $HOME>
LINKS="
config_files/zprofile:.zprofile
config_files/zshrc:.zshrc
config_files/vimrc:.vimrc
config_files/vimrc:.config/nvim/init.vim
config_files/tigrc:.tigrc
config_files/CLAUDE.md:.claude/CLAUDE.md
bin/dotfiles:.local/bin/dotfiles
"

BACKUP_DIR=${BACKUP_DIR:-$HOME/.dotfiles_backup/$(date -u +%Y%m%dT%H%M%SZ)}

# link_state SRC DST → ok | missing | wrong | file
link_state() {
	local src=$1 dst=$2
	if [ -L "$dst" ]; then
		[ "$(readlink "$dst")" = "$src" ] && echo ok || echo wrong
	elif [ -e "$dst" ]; then
		echo file
	else
		echo missing
	fi
}

# backup_target DST: move anything that isn't our link out of the way.
# Empty regular files are removed instead of backed up.
backup_target() {
	local dst=$1 rel
	[ -e "$dst" ] || [ -L "$dst" ] || return 0
	if [ -f "$dst" ] && [ ! -L "$dst" ] && [ ! -s "$dst" ]; then
		rm -f "$dst"
		return
	fi
	rel=${dst#"$HOME"/}
	mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
	mv "$dst" "$BACKUP_DIR/$rel"
	ok "backed up ~/$rel → ${BACKUP_DIR/#$HOME/~}/$rel"
}

# check_links → prints a report, returns 1 when something needs fixing
check_links() {
	local entry src dst state bad=0
	for entry in $LINKS; do
		src=$DOTFILES_DIR/${entry%%:*}
		dst=$HOME/${entry#*:}
		state=$(link_state "$src" "$dst")
		case $state in
			ok) ok "~/${entry#*:}" ;;
			missing) warn "~/${entry#*:}: missing"; bad=1 ;;
			wrong) warn "~/${entry#*:}: links to $(readlink "$dst")"; bad=1 ;;
			file) warn "~/${entry#*:}: is a regular file, not a link"; bad=1 ;;
		esac
	done
	return $bad
}

# fix_links → back up conflicting targets and (re)create the links
fix_links() {
	local entry src dst
	for entry in $LINKS; do
		src=$DOTFILES_DIR/${entry%%:*}
		dst=$HOME/${entry#*:}
		[ "$(link_state "$src" "$dst")" = ok ] && continue
		[ -e "$src" ] || { warn "source missing: $src"; continue; }
		backup_target "$dst"
		mkdir -p "$(dirname "$dst")"
		ln -s "$src" "$dst" && ok "linked ~/${entry#*:}"
	done
}
