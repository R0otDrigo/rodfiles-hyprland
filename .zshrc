# ---- Historial ----
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

# ---- Comportamiento ----
setopt AUTO_CD            # escribe una carpeta para entrar en ella
setopt INTERACTIVE_COMMENTS
bindkey -e                # atajos estilo emacs (Ctrl+A, Ctrl+E, ...)
bindkey '^[[1;5C' forward-word   # Ctrl+→
bindkey '^[[1;5D' backward-word  # Ctrl+←
bindkey '^[[H' beginning-of-line # Inicio
bindkey '^[[F' end-of-line       # Fin
bindkey '^[[3~' delete-char      # Supr

# ---- Autocompletado ----
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select                       # menú navegable con flechas
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' # sin distinguir mayúsculas
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ---- Búsqueda en historial con flechas (según lo ya escrito) ----
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# ---- Alias ----
alias ls='ls --color=auto'
alias ll='ls -lah'
alias grep='grep --color=auto'
# dotfiles: funciona como git para tus configuraciones (ver ~/.github/README.md)
alias dots='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'

# ---- Herramientas ----
# fzf: Ctrl+R historial, Ctrl+T archivos, Alt+C carpetas (colores de la terminal = paleta del fondo)
export FZF_DEFAULT_OPTS="--height=45% --layout=reverse --border=rounded --info=inline-right \
  --prompt='❯ ' --pointer='▌' --marker='+' \
  --color=bg+:0,fg+:15,hl:5,hl+:5,info:8,prompt:5,pointer:5,marker:13,spinner:13,header:8,border:8,gutter:-1"
command -v fd >/dev/null && export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git' \
  FZF_CTRL_T_COMMAND='fd --type f --hidden --exclude .git' FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
command -v fzf >/dev/null && source <(fzf --zsh)
# zoxide: "z carpeta" salta a carpetas que ya visitaste
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
# yazi: "y" abre yazi y al salir te deja en la carpeta donde estabas
y() {
  local tmp="$(mktemp -t yazi-cwd.XXXXXX)" cwd
  yazi "$@" --cwd-file="$tmp"
  cwd="$(<"$tmp")"; [[ -n "$cwd" && "$cwd" != "$PWD" ]] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

# ---- Plugins (paquetes de pacman) ----
[[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=8"
# syntax-highlighting debe ir al final
[[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[command]='fg=magenta,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=magenta'
ZSH_HIGHLIGHT_STYLES[alias]='fg=magenta'
ZSH_HIGHLIGHT_STYLES[function]='fg=magenta'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=red'
ZSH_HIGHLIGHT_STYLES[path]='fg=13,underline'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=8'

# ---- Prompt ----
command -v starship >/dev/null && eval "$(starship init zsh)"
