# Programas instalados en tu usuario (claude, herdr, ...)
typeset -U path PATH
path=("$HOME/.local/bin" $path)
export PATH
export EDITOR=nano VISUAL=nano
