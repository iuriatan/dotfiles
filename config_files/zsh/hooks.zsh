# Command interpretation hooks:
#  - remember the last exit status for the prompt (_dot_last_status)
#  - print the current datetime (ISO 8601 extended) after each command
#  - list the directory after a successful cd

typeset -g _dot_last_status=0 _dot_cmd_ran=0

_dot_preexec() { _dot_cmd_ran=1 }

_dot_precmd() {
	_dot_last_status=$?
	if (( _dot_cmd_ran )); then
		_dot_cmd_ran=0
		local z ts
		strftime -s ts '%Y-%m-%dT%H:%M:%S' $EPOCHSECONDS
		strftime -s z '%z' $EPOCHSECONDS
		print -P "%F{8}${ts}${z[1,3]}:${z[4,5]}%f"
	fi
}

# Only in the interactive top-level shell: never inside $(...) subshells
_dot_chpwd() {
	[[ -o interactive ]] && (( ZSH_SUBSHELL == 0 )) && ls
}

add-zsh-hook preexec _dot_preexec
add-zsh-hook chpwd _dot_chpwd
# Must run first so $? still holds the command's exit status
precmd_functions=(_dot_precmd ${precmd_functions:#_dot_precmd})
