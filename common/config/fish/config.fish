#---- ENV (every fish, interactive or not) ----#############################
set -gx SHELL (status fish-path)
set -gx EMAIL slugbyte@slugbyte.com
set -gx FULLNAME 'Duncan Marsh'

switch (uname)
    case Darwin
        set -gx SLUGBYTE_OS mac
        set -gx w ~/Work
        set -gx trash ~/.Trash
        set -gx COPYER pbcopy
        set -gx HOMEBREW_PREFIX /opt/homebrew
        set -gx HOMEBREW_CELLAR /opt/homebrew/Cellar
        set -gx HOMEBREW_REPOSITORY /opt/homebrew
        fish_add_path -gP --move /opt/homebrew/bin /opt/homebrew/sbin
    case Linux
        set -gx SLUGBYTE_OS linux
        set -gx w ~/workspace
        set -gx trash ~/.local/share/Trash/files
        set -gx COPYER wl-copy
end

# dir shortcuts
set -gx drop ~/Dropbox
set -gx code $w/code
set -gx conf $w/conf
set -gx play $w/play
set -gx note $w/note
set -gx data $drop/data
set -gx gang $drop/gang
set -gx hide $drop/hide
set -gx user $drop/user
set -gx temp ~/Downloads
set -gx image $data/image
set -gx video $data/video

fish_add_path -gP --move ~/.local/bin $conf/common/bin $conf/$SLUGBYTE_OS/bin

set -gx EDITOR hx
set -gx VISUAL hx
set -gx TOPER btop
set -gx LC_ALL en_US.UTF-8
set -gx PAGER less
set -gx MANPAGER less
set -gx LESSKEYIN ~/.config/less/lessrc # my less keybinds, needs less >= 582
set -gx LESSHISTFILE -
set -gx RUST_BACKTRACE full
set -gx CARGO_INSTALL_ROOT ~/.local # cargo install puts binarys in ~/.local/bin
set -gx CARGO_HOME ~/.local/share/cargo
set -gx RUSTUP_HOME ~/.local/share/rustup
set -gx GOBIN ~/.local/bin
set -gx GOPATH ~/.local/share/go
set -gx TRY_PATH $play

# machine-local secrets (gitignored)
test -f $__fish_config_dir/secrets.fish; and source $__fish_config_dir/secrets.fish

status is-interactive; or return

#---- INTERACTIVE ----#######################################################
set -g fish_greeting
set -gx GPG_TTY (tty)

command -q zoxide; and zoxide init fish | source
command -q mise; and mise activate fish | source
command -q try-cli; and try-cli init | source
fish_add_path -gP --move ~/.local/bin # keep my bins ahead of mise

source $__fish_config_dir/theme.fish

# force safeutils
alias syscp (command -s cp)
alias sysmv (command -s mv)
alias sysrm (command -s rm)
alias mv "echo use move or sysmv"
alias cp "echo use copy or syscp"
alias rm "echo use trash or sysrm"

# ls/eza
alias ls "eza -F --group-directories-first"
alias ll "ls -la --git --no-user"
alias la "ls -a"
alias l1 "ls -1a"
alias tree "ls --tree -L 2"
alias treee "ls --tree"

# general
alias R "source $__fish_config_dir/config.fish"
# alias e hx
alias E "e ."
alias j z
alias J zi
alias md "mkdir -p"
alias calc "calc -p"
alias .. "cd .."
alias binmake "chmod a+x"
alias manfzf "man -k . | fzf --preview 'man {1}' | awk '{print \$1}' | xargs man"

# zig
alias t "zig test -freference-trace=10"

switch $SLUGBYTE_OS
    case mac
        alias xu "brew update && brew upgrade"
        alias xi "brew install"
        alias xs "brew search"
        alias xr "brew uninstall"
        alias xq "brew info"
        alias clip pbcopy
        alias b "zig build -freference-trace=10 --summary failures"
    case linux
        alias xu omarchy-update
        alias xi omarchy-pkg-install
        alias xia omarchy-pkg-aur-install
        alias xr omarchy-pkg-remove
        alias clip wl-copy
        alias open xdg-open
        alias b "zig build -freference-trace=10 --summary failures -Dtarget=x86_64-linux-gnu"
end
