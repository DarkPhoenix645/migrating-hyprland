# -----------------------------
# BASIC SETTINGS
# -----------------------------
set fish_greeting
set VIRTUAL_ENV_DISABLE_PROMPT "1"
set -xU MANPAGER "sh -c 'col -bx | bat -l man -p'"
set -xU MANROFFOPT "-c"
set -x SHELL /usr/bin/fish

# -----------------------------
# QT / ENV
# -----------------------------
if type -q qtile
    set -x QT_QPA_PLATFORMTHEME "qt5ct"
end

set -U __done_min_cmd_duration 10000
set -U __done_notification_urgency_level low

# -----------------------------
# LOAD PROFILE
# -----------------------------
if test -f ~/.fish_profile
    source ~/.fish_profile
end

# -----------------------------
# PATH SETUP
# -----------------------------
if test -d ~/.local/bin
    if not contains -- ~/.local/bin $PATH
        set -p PATH ~/.local/bin
    end
end

if test -d ~/Applications/depot_tools
    if not contains -- ~/Applications/depot_tools $PATH
        set -p PATH ~/Applications/depot_tools
    end
end

# bun + go
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH

set --export GOBIN $HOME/go/bin
set --export PATH $GOBIN $PATH

fish_add_path /home/nilanjan/.spicetify
fish_add_path -a "/home/nilanjan/.foundry/bin"

# -----------------------------
# ⭐ STARSHIP (ORIGINAL ONLY)
# -----------------------------
function starship_transient_prompt_func
    starship module character
end

if status is-interactive
    if test "$TERM" != "linux"
        starship init fish | source
    end
end

# -----------------------------
# TERMINAL COLORS (HYPRLAND)
# -----------------------------
if test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
end

# -----------------------------
# COMMAND NOT FOUND
# -----------------------------
source /usr/share/doc/find-the-command/ftc.fish

# -----------------------------
# FUNCTIONS
# -----------------------------
function history
    builtin history --show-time='%F %T '
end

function backup --argument filename
    cp $filename $filename.bak
end

function copy
    set count (count $argv | tr -d \n)
    if test "$count" = 2; and test -d "$argv[1]"
        set from (echo $argv[1] | string trim --right --chars=/)
        set to (echo $argv[2])
        command cp -r $from $to
    else
        command cp $argv
    end
end

function cleanup
    while pacman -Qdtq
        sudo pacman -R (pacman -Qdtq)
    end
end

# -----------------------------
# BANG (!!, !$)
# -----------------------------
function __history_previous_command
    switch (commandline -t)
    case "!"
        commandline -t $history[1]; commandline -f repaint
    case "*"
        commandline -i !
    end
end

function __history_previous_command_arguments
    switch (commandline -t)
    case "!"
        commandline -t ""
        commandline -f history-token-search-backward
    case "*"
        commandline -i '$'
    end
end

if [ "$fish_key_bindings" = fish_vi_key_bindings ]
    bind -Minsert ! __history_previous_command
    bind -Minsert '$' __history_previous_command_arguments
else
    bind ! __history_previous_command
    bind '$' __history_previous_command_arguments
end

# -----------------------------
# ALIASES
# -----------------------------

# original clear fix
alias clear "printf '\033[2J\033[3J\033[1;1H'"
alias celar "printf '\033[2J\033[3J\033[1;1H'"
alias claer "printf '\033[2J\033[3J\033[1;1H'"

alias pamcan pacman
alias q 'qs -c ii'

# kitty ssh fix
if test "$TERM" = "xterm-kitty"
    alias ssh 'kitten ssh'
end

# eza replacements
alias ls 'eza -al --color=always --group-directories-first --icons'
alias la 'eza -a --color=always --group-directories-first --icons'
alias ll 'eza -l --color=always --group-directories-first --icons'
alias lt 'eza -aT --color=always --group-directories-first --icons'
alias l. 'eza -ald --color=always --group-directories-first --icons .*'

abbr cat 'bat --style header,snip,changes'

if not test -x /usr/bin/yay; and test -x /usr/bin/paru
    alias yay 'paru'
end

# navigation
alias .. 'cd ..'
alias ... 'cd ../..'
alias .... 'cd ../../..'
alias ..... 'cd ../../../..'
alias ...... 'cd ../../../../..'

# misc
alias grep 'ugrep --color=auto'
alias egrep 'ugrep -E --color=auto'
alias fgrep 'ugrep -F --color=auto'
alias ip 'ip -color'
alias hw 'hwinfo --short'
alias please 'sudo'

# mirrors
alias mirror 'sudo reflector -f 30 -l 30 --number 10 --verbose --save /etc/pacman.d/mirrorlist'

# -----------------------------
# FASTFETCH
# -----------------------------
function __run_fastfetch_once --on-event fish_prompt
    if not set -q __fastfetch_ran
        set -g __fastfetch_ran 1
        fastfetch --pipe false --logo arch --config neofetch.jsonc
    end
end

# -----------------------------
# EXTERNAL
# -----------------------------
test -s ~/.config/envman/load.fish; and source ~/.config/envman/load.fish


# Claude Code Openrouter Connect

set -x OPENROUTER_API_KEY ""
set -x ANTHROPIC_BASE_URL "https://openrouter.ai/api"
set -x ANTHROPIC_AUTH_TOKEN $OPENROUTER_API_KEY
set -x ANTHROPIC_API_KEY ""
