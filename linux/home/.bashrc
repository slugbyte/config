# SET ENVIRONMENT
# NOTE: fish is the daily driver (common/config/fish/config.fish), this is just
# enough env for bash (PATH must be set properly or it will bork everyting)
export SHELL=$(which bash)
export w="$HOME/workspace"
export conf="$w/conf"
export PATH="$HOME/.local/bin:$conf/common/bin:$conf/linux/bin:$PATH"
export EDITOR=hx
export VISUAL=hx
export COPYER=wl-copy

# EXIT IF NOT INTERACTIVE
[[ $- != *i* ]] && return

# LOAD OMARCHY
source ~/.local/share/omarchy/default/bash/rc

# LOAD THEME
source ~/.config/bash/theme.sh

# SET ALIASES
alias R="source ~/.bashrc"
