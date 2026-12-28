<div align="center">

# Ghostshell

**Mi escritorio en Arch Linux: Hyprland con un shell propio hecho en Quickshell.**
Los colores de todo el sistema salen del fondo de pantalla.

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=flat-square&logo=archlinux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-0.57_·_Lua-58E1FF?style=flat-square&logo=hyprland&logoColor=black)
![Quickshell](https://img.shields.io/badge/Quickshell-QML-dbb9f9?style=flat-square&logo=qt&logoColor=black)
![matugen](https://img.shields.io/badge/matugen-Material_You-f3b7be?style=flat-square)

![Escritorio](assets/desktop.webp)

</div>

## Qué hay aquí

Ghostshell es el shell que dibuja la barra, la isla de arriba, el launcher, el centro de control, la pantalla de
bloqueo y la de inicio de sesión. Está escrito en QML sobre [Quickshell](https://quickshell.outfoxxed.me) y hace
el trabajo que en otros setups se reparten Waybar, Rofi, swaync, hyprlock y hyprpaper.

Cuando cambias el fondo con <kbd>Super</kbd>+<kbd>W</kbd>, [matugen](https://github.com/InioX/matugen) saca una
paleta de la imagen y la aplica a Ghostshell, a los bordes de Hyprland, a kitty, a la pantalla de inicio y, a través
de los colores de la terminal, a starship, zsh, fzf, yazi y Claude Code.

## Capturas

<table>
  <tr>
    <td width="50%"><img src="assets/dash-crop.webp" alt="Dashboard"><br><sub><b>Dashboard</b> · clic en la hora: calendario y lo que suena</sub></td>
    <td width="50%"><img src="assets/launcher-crop.webp" alt="Launcher"><br><sub><b>Launcher</b> · apps y carpetas, se ordena por uso</sub></td>
  </tr>
  <tr>
    <td><img src="assets/wallpaper-crop.webp" alt="Selector de fondos"><br><sub><b>Selector de fondos</b> · <kbd>Super</kbd>+<kbd>W</kbd>, regenera la paleta</sub></td>
    <td><img src="assets/power-crop.webp" alt="Menú de apagado"><br><sub><b>Menú de apagado</b> · <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>P</kbd></sub></td>
  </tr>
  <tr>
    <td><img src="assets/cc-crop.webp" alt="Centro de control"><br><sub><b>Centro de control</b> · wifi, bluetooth, volumen, brillo, perfil de energía</sub></td>
    <td><img src="assets/login.webp" alt="Pantalla de inicio"><br><sub><b>Inicio de sesión</b> · greetd + Ghostshell, con el fondo difuminado</sub></td>
  </tr>
</table>

![Terminal](assets/terminal.webp)
<sub>kitty con starship a la izquierda y yazi a la derecha, los dos con la paleta del fondo.</sub>

## Partes

| | |
|---|---|
| Barra | Workspaces con un indicador que se estira al moverse, título de la ventana, bandeja, wifi, bluetooth, volumen y batería |
| Isla | Cambia de forma según lo que pase: reloj, música, notificaciones, OSD de volumen y brillo, launcher, dashboard |
| Centro de control | Redes wifi con contraseña, dispositivos bluetooth, sliders, no molestar, perfiles de energía, historial de notificaciones |
| Notificaciones | Servidor propio; aparecen en la isla y se guardan en el centro de control |
| Bloqueo | Con PAM, fondo difuminado, controles de música y suspensión. hypridle bloquea a los 5 min y suspende a los 15 |
| Inicio de sesión | greetd con Ghostshell corriendo en un Hyprland mínimo; desbloquea gnome-keyring al entrar |
| Fondo | Transición con fundido y un poco de zoom; las miniaturas salen de `~/Pictures/Wallpapers` |

## Atajos

| Atajo | Acción |
|---|---|
| <kbd>Super</kbd>+<kbd>Enter</kbd> | Terminal (kitty) |
| <kbd>Super</kbd>+<kbd>Space</kbd> / <kbd>R</kbd> | Launcher |
| <kbd>Super</kbd>+<kbd>E</kbd> | Archivos (yazi) |
| <kbd>Super</kbd>+<kbd>B</kbd> | Navegador |
| <kbd>Super</kbd>+<kbd>W</kbd> | Cambiar fondo |
| <kbd>Super</kbd>+<kbd>L</kbd> | Bloquear |
| <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>P</kbd> | Menú de apagado |
| <kbd>Super</kbd>+<kbd>Q</kbd> / <kbd>F</kbd> / <kbd>V</kbd> | Cerrar / pantalla completa / flotante |
| <kbd>Super</kbd>+<kbd>1…0</kbd> | Ir al workspace (con <kbd>Shift</kbd>: mover la ventana) |
| <kbd>Super</kbd>+<kbd>Tab</kbd> | Workspace anterior |
| <kbd>Super</kbd>+<kbd>S</kbd> | Scratchpad |
| <kbd>Impr</kbd> / <kbd>Shift</kbd>+<kbd>Impr</kbd> | Captura completa / de una zona (se copia sola) |

## Cómo funcionan los colores

```
fondo.png ──► aurora-theme ──► matugen ──┬─► ~/.local/state/aurora/colors.json  → Ghostshell (se recarga solo)
                                         ├─► ~/.config/hypr/colors.lua          → bordes de ventana
                                         ├─► ~/.config/kitty/colors-aurora.conf → kitty → starship, zsh, fzf, yazi…
                                         └─► /etc/greetd/aurora/theme/          → pantalla de inicio
```

Las plantillas están en [`.config/matugen/templates`](../.config/matugen/templates). El verde, el amarillo, el azul y
el cian de la terminal se ajustan al tono del fondo, así el resaltado de código no pierde contraste.

## Estructura

Por dentro el proyecto empezó llamándose Aurora, y ese nombre sigue en los scripts y las carpetas (`aurora-theme`, `aurora-greeter`…).

```
.config/
├── hypr/              hyprland.lua, hypridle.conf, colors.lua (generado)
├── quickshell/        Ghostshell
│   ├── shell.qml      punto de entrada e IPC (qs ipc call …)
│   ├── config/        tema, iconos, paleta
│   ├── services/      audio, red, bluetooth, batería, notificaciones, apps, fondo…
│   └── modules/       bar, island, controlcenter, lock, background
├── aurora-greeter/    pantalla de inicio + install.sh
├── matugen/           config y plantillas de color
├── kitty/  yazi/  fontconfig/  gtk-3.0/  gtk-4.0/
└── starship.toml
.local/bin/            aurora-theme, aurora-icons, aurora-greeter-sync, screenshot, teclado
```

## Instalación

> Está hecho para mi portátil (pantalla 2560×1600 a 165 Hz, escala 1.25). Revisa el bloque `hl.monitor` de
> `hyprland.lua` antes de usarlo en otro equipo.

Primero los paquetes:

```sh
sudo pacman -S hyprland quickshell greetd hypridle matugen kitty zsh starship yazi fzf fd zoxide \
  zsh-autosuggestions zsh-syntax-highlighting grim slurp wl-clipboard brightnessctl imagemagick \
  ttf-jetbrains-mono-nerd inter-font noto-fonts noto-fonts-emoji papirus-icon-theme adw-gtk-theme \
  xdg-desktop-portal-hyprland hyprpolkitagent gnome-keyring networkmanager bluez
```

Luego los dotfiles. Es un repo bare, así que los archivos quedan en su sitio y no hacen falta enlaces:

```sh
git clone --bare https://github.com/R0otDrigo/rodfiles-hyprland.git ~/.dotfiles
alias dots='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dots checkout            # si choca con archivos que ya existen, muévelos y repite
dots config status.showUntrackedFiles no
```

Por último, los fondos, los iconos y la pantalla de inicio:

```sh
mkdir -p ~/Pictures/Wallpapers          # pon aquí tus fondos
aurora-icons violet                     # Papirus con carpetas del color que quieras
sudo ~/.config/aurora-greeter/install.sh
```

El cursor es [Bibata Modern Classic](https://github.com/ful1e5/Bibata_Cursor), descomprimido en `~/.local/share/icons`.

## Créditos

- [Quickshell](https://quickshell.outfoxxed.me), de outfoxxed
- [matugen](https://github.com/InioX/matugen), de InioX
- Referencias: [caelestia](https://github.com/caelestia-dots/shell), [noctalia](https://github.com/noctalia-dev/noctalia-shell) y la isla dinámica de iOS
- Paleta base de respaldo: [Catppuccin Mocha](https://github.com/catppuccin/catppuccin)
