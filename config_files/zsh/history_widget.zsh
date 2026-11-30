# Up/Down cycle through history entries that *start with* the typed text
# (newest first), then entries that *contain* it (newest first). No duplicates.
# Typing anything resets the search; Down past the first match restores the
# original text.

typeset -g  _dh_query='' _dh_last=$'\0'
typeset -gi _dh_idx=0
typeset -ga _dh_matches

_dh_search() {
	local q=$1 line
	local -a pre sub
	local -A seen
	_dh_matches=()
	# $history keys are event numbers; (On) sorts them newest first
	local i
	for i in ${(On)${(k)history}}; do
		line=$history[$i]
		[[ $line == $q || -n ${seen[$line]} ]] && continue
		if [[ $line == ${q}* ]]; then
			pre+=("$line"); seen[$line]=1
		elif [[ $line == *${q}* ]]; then
			sub+=("$line"); seen[$line]=1
		fi
	done
	_dh_matches=("${pre[@]}" "${sub[@]}")
}

_dh_active() {
	[[ $LASTWIDGET == _dot_hist_(up|down) && $BUFFER == $_dh_last ]]
}

_dot_hist_up() {
	# In a multi-line buffer, move between lines first
	if ! _dh_active && [[ $LBUFFER == *$'\n'* ]]; then
		zle up-line; return
	fi
	if ! _dh_active; then
		_dh_query=$BUFFER _dh_idx=0
		_dh_search "$_dh_query"
	fi
	if (( _dh_idx < $#_dh_matches )); then
		(( _dh_idx++ ))
		BUFFER=$_dh_matches[_dh_idx]
		CURSOR=$#BUFFER
	fi
	_dh_last=$BUFFER
}

_dot_hist_down() {
	if ! _dh_active; then
		zle down-line-or-history; return
	fi
	if (( _dh_idx > 1 )); then
		(( _dh_idx-- ))
		BUFFER=$_dh_matches[_dh_idx]
	else
		_dh_idx=0
		BUFFER=$_dh_query
	fi
	CURSOR=$#BUFFER
	_dh_last=$BUFFER
}

zle -N _dot_hist_up
zle -N _dot_hist_down

for _km in emacs viins; do
	bindkey -M $_km '^[[A' _dot_hist_up
	bindkey -M $_km '^[OA' _dot_hist_up
	bindkey -M $_km '^[[B' _dot_hist_down
	bindkey -M $_km '^[OB' _dot_hist_down
	[[ -n ${terminfo[kcuu1]} ]] && bindkey -M $_km "${terminfo[kcuu1]}" _dot_hist_up
	[[ -n ${terminfo[kcud1]} ]] && bindkey -M $_km "${terminfo[kcud1]}" _dot_hist_down
done
unset _km
