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
    local mark='\[\e[34m\]❯\[\e[0m\]'
    ((status != 0)) && mark='\[\e[31m\]❯\[\e[0m\]'
    PS1="\[\e[1;36m\]\w\[\e[0m\]\$(__igris_branch) $mark "
}

PROMPT_COMMAND="__igris_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
