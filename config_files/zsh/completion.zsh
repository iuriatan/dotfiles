# Completion + faded inline suggestion of the last matching command.
# Suggestion: zsh-autosuggestions (installed by `dotfiles deps`).
# Accept it with Tab or Right-arrow; Tab falls back to normal completion.

autoload -Uz compinit
mkdir -p ${XDG_CACHE_HOME:-$HOME/.cache}/zsh
compinit -d ${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump

ZSH_AUTOSUGGEST_STRATEGY=(history)       # most recent history entry with the same prefix
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'    # faded
ZSH_AUTOSUGGEST_CLEAR_WIDGETS=(
	history-search-forward history-search-backward history-beginning-search-forward
	history-beginning-search-backward up-line-or-history down-line-or-history
	accept-line copy-earlier-word _dot_hist_up _dot_hist_down
)
ZSH_AUTOSUGGEST_ACCEPT_WIDGETS=(forward-char end-of-line vi-forward-char vi-end-of-line vi-add-eol)

for _f in \
	${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh} \
	/usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
	/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
	$HOME/.nix-profile/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
	/run/current-system/sw/share/zsh-autosuggestions/zsh-autosuggestions.zsh
do
	[[ -r $_f ]] && { source $_f; break }
done
unset _f

# Tab: accept the suggestion when one is shown, otherwise complete
_dot_tab() {
	if [[ -n $POSTDISPLAY ]] && (( $+widgets[autosuggest-accept] )); then
		zle autosuggest-accept
	else
		zle expand-or-complete
	fi
}
zle -N _dot_tab
bindkey '^I' _dot_tab

# Right-arrow → forward-char (accepts the suggestion at end of line)
bindkey '^[[C' forward-char
bindkey '^[OC' forward-char
