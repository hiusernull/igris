[[ $- != *i* ]] && return

HISTSIZE=20000
HISTFILESIZE=40000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend checkwinsize globstar autocd cdspell 2>/dev/null
PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

alias ls='ls --color=auto --group-directories-first'
alias ll='ls -lh'
alias la='ls -lAh'
alias grep='grep --color=auto'
alias ip='ip -color=auto'
alias diff='diff --color=auto'
alias v='nvim'

export QT_QPA_PLATFORMTHEME="${QT_QPA_PLATFORMTHEME:-qt6ct:qt5ct}"
export EDITOR=nvim
export VISUAL=nvim
export MANPAGER='nvim +Man!'
export LESS='-R --mouse'

__igris_branch() {
    local head
    head=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null) || return
    printf ' \001\e[35m\002%s\001\e[0m\002' "$head"
}

__igris_prompt() {
    local status=$?
    if [[ ${IGRIS_TERMINAL:-} == 1 ]]; then
        PS1='\W \$ '
        return
    fi
    local mark='\[\e[34m\]❯\[\e[0m\]'
    ((status != 0)) && mark='\[\e[31m\]❯\[\e[0m\]'
    PS1="\[\e[1;36m\]\w\[\e[0m\]\$(__igris_branch) $mark "
}

PROMPT_COMMAND="__igris_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

__igris_complete() {
    local word=${COMP_WORDS[COMP_CWORD]}
    case $COMP_CWORD in
    1) mapfile -t COMPREPLY < <(compgen -W "install uninstall style terminal wall color gradient mode pick restore scheme doctor sddm" -- "$word") ;;
    2)
        case ${COMP_WORDS[1]} in
        style) mapfile -t COMPREPLY < <(compgen -W "windows xp 2000 macos gnome kde hyprland terminal return" -- "$word") ;;
        terminal) mapfile -t COMPREPLY < <(compgen -W "open help lock" -- "$word") ;;
        wall) mapfile -t COMPREPLY < <(compgen -W "next prev random" -- "$word"; compgen -f -- "$word") ;;
        mode | gradient) mapfile -t COMPREPLY < <(compgen -W "dark light" -- "$word") ;;
        pick) mapfile -t COMPREPLY < <(compgen -W "theme" -- "$word") ;;
        esac
        ;;
    3) [[ ${COMP_WORDS[1]} == wall || ${COMP_WORDS[1]} == color ]] && mapfile -t COMPREPLY < <(compgen -W "dark light" -- "$word") ;;
    esac
}
complete -o filenames -F __igris_complete igris
