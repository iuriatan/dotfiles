# Command interpretation hooks:
#  - remember the last exit status for the prompt (_dot_last_status)
#  - list the directory after a successful cd

typeset -g _dot_last_status=0

_dot_precmd() {
	_dot_last_status=$?
}

# Only in the interactive top-level shell: never inside $(...) subshells
_dot_chpwd() {
	[[ -o interactive ]] && (( ZSH_SUBSHELL == 0 )) && ls
}

add-zsh-hook chpwd _dot_chpwd
# Must run first so $? still holds the command's exit status
precmd_functions=(_dot_precmd ${precmd_functions:#_dot_precmd})
