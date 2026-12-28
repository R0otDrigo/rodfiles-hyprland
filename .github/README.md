# Dotfiles · Arch + Hyprland + Aurora

Configuración personal: Hyprland (Lua), **Aurora** (shell propio en Quickshell: barra, isla dinámica,
launcher, centro de control, bloqueo, greeter), colores generados desde el fondo con matugen,
kitty, zsh + starship, yazi.

## Restaurar en un equipo nuevo
```sh
git clone --bare <URL-del-repo> ~/.dotfiles
alias dots='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dots checkout          # si avisa de archivos existentes, muévelos y repite
dots config status.showUntrackedFiles no
sudo ~/.config/aurora-greeter/install.sh   # pantalla de inicio
```

## Uso diario
```sh
dots status
dots add ~/.config/kitty/kitty.conf
dots commit -m "kitty: cambio X"
dots push
```
