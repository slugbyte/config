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
# Lackluster colors for eza, restored from the pre-split env.sh.
set -gx EZA_COLORS 'ex=38;2;120;153;120:fi=38;2;204;204;204:di=38;2;85;85;85:b0=38;2;215;0;0:or=38;2;215;0;0:ln=38;2;112;128;144:lp=38;2;112;128;144:lc=38;2;112;128;144:lm=38;2;112;128;144:bd=38;2;119;136;170:cd=38;2;119;136;170:pi=38;2;119;136;170:so=38;2;119;136;170:ur=38;2;122;122;122:uw=38;2;122;122;122:ux=38;2;122;122;122:ue=38;2;122;122;122:gr=38;2;122;122;122:gw=38;2;122;122;122:gx=38;2;122;122;122:tr=38;2;122;122;122:tw=38;2;122;122;122:tx=38;2;122;122;122:su=38;2;122;122;122:sf=38;2;122;122;122:xa=38;2;122;122;122:hd=38;2;68;68;68:bl=38;2;122;122;122:cc=38;2;122;122;122:da=38;2;122;122;122:in=38;2;122;122;122:xx=38;2;122;122;122:ga=38;2;120;153;120:gd=38;2;255;170;136:gm=38;2;119;136;170:gv=38;2;119;136;170:gt=38;2;119;136;170:df=38;2;122;122;122:ds=38;2;122;122;122:sb=38;2;85;85;85:sn=38;2;170;170;170:uu=38;2;85;85;85:un=38;2;85;85;85:gu=38;2;85;85;85:gn=38;2;85;85;85:sc=38;2;204;204;204:bu=38;2;204;204;204:cm=38;2;122;122;122:tm=38;2;122;122;122:co=38;2;122;122;122:do=38;2;122;122;122:cr=38;2;255;170;136:im=38;2;122;122;122:lo=38;2;122;122;122:mu=38;2;122;122;122:vi=38;2;122;122;122:mp=38;2;122;122;122'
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
