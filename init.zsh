# tmuxLsd is autoloaded by Zim from this module's functions/ directory, so
# nothing needs to happen at load time beyond bailing out cleanly when tmux
# isn't installed.
(( ${+commands[tmux]} )) || return
