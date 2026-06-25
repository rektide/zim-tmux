0=${(%):-%x}

# Module is a no-op without tmux.
(( ${+commands[tmux]} )) || return

# Source the dual-mode tmuxLsd script. Because it is being sourced (not
# executed), ZSH_EVAL_CONTEXT != toplevel, so it only DEFINES the tmuxLsd
# function and does not run anything during module load.
source "${0:A:h}/tmuxLsd"
