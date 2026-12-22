# History
HISTFILE=~/.zsh_history; HISTSIZE=50000; SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE AUTO_CD INTERACTIVE_COMMENTS
bindkey -e                                    # Emacs-style keys: Ctrl+A, Ctrl+E, Alt+F

# Completion: Tab opens a menu, matching ignores case
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# Aliases
alias ls='eza -1 --color=always --icons=always --hyperlink --group-directories-first'
alias lsl="ls -lXh"
alias cat='bat'
alias nv="nvim"
# alias rm='rm -i'
# alias mkdir='mkdir -p'
# alias rr="ranger"

# Keybinds
# bindkey "^[[1;3C" forward-word
# bindkey "^[[1;3D" backward-word
y() {
  local tmp="$(mktemp -t yazi-cwd.XXXXXX)" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(<"$tmp")" && [[ -n $cwd && $cwd != $PWD ]]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}
_yazi_widget() {
  zle push-input
  BUFFER="y"
  zle accept-line
}
zle -N _yazi_widget
bindkey '^O' _yazi_widget
bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word

# Tool hooks
eval "$(zoxide init zsh --cmd cd)"   # cd learns your folders: 'cd proj' jumps to ~/code/project
eval "$(direnv hook zsh)"           # loads per-folder .envrc files
source <(fzf --zsh)                 # Ctrl+R fuzzy history, Ctrl+T file picker
eval "$(starship init zsh)"         # the prompt

# Auto-activate a Python .venv when you cd into a project
# autoload -Uz add-zsh-hook
# _auto_venv() {
#   if [[ -f .venv/bin/activate ]]; then
#     [[ -z $VIRTUAL_ENV ]] && source .venv/bin/activate
#   elif [[ -n $VIRTUAL_ENV ]]; then
#     deactivate
#   fi
# }
# add-zsh-hook chpwd _auto_venv

# Unknown command: say which package provides it
command_not_found_handler() {
  print -u2 "zsh: command not found: $1"
  pacman -F "$1" 2>/dev/null
  return 127
}

fastfetch

# Plugins go last, syntax highlighting very last
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Terminal theme
# fpath+=("$(brew --prefix)/share/zsh/site-functions")
# autoload -U promptinit; promptinit
# print() {
#   [ 0 -eq $# -a "prompt_pure_precmd" = "${funcstack[-1]}" ] || builtin print "$@";
# }
# prompt pure
# prompt_newline='%666v'
# PROMPT=" $PROMPT"
