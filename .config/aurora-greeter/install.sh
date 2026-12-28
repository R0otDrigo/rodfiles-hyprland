#!/usr/bin/env bash
# Instala la pantalla de inicio de Aurora con greetd.
# Uso:  sudo ~/.config/aurora-greeter/install.sh
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
[[ $EUID -eq 0 ]] || { echo "Ejecútalo con sudo"; exit 1; }

echo "==> Instalando greetd"
pacman -S --needed --noconfirm greetd

echo "==> Copiando la pantalla de inicio a /etc/greetd/aurora"
rm -rf /etc/greetd/aurora
install -d /etc/greetd/aurora
cp -r "$SRC/shell.qml" "$SRC/config" "$SRC/components" /etc/greetd/aurora/
install -m 644 "$SRC/hyprland.lua" /etc/greetd/hyprland.lua
chmod -R a+rX /etc/greetd/aurora

echo "==> Carpeta de tema (fondo + colores) que tu usuario actualiza al cambiar de fondo"
OWNER="${SUDO_USER:-rodx}"
install -d -o "$OWNER" -m 755 /etc/greetd/aurora/theme
OHOME=$(getent passwd "$OWNER" | cut -d: -f6)
[[ -f "$OHOME/.local/state/aurora/wallpaper" ]] && \
  sudo -u "$OWNER" "$OHOME/.local/bin/aurora-greeter-sync" "$(cat "$OHOME/.local/state/aurora/wallpaper")" || true

echo "==> Cursor Bibata para la pantalla de inicio"
[[ -d "$OHOME/.local/share/icons/Bibata-Modern-Classic" ]] && \
  { rm -rf /usr/share/icons/Bibata-Modern-Classic; cp -r "$OHOME/.local/share/icons/Bibata-Modern-Classic" /usr/share/icons/; chmod -R a+rX /usr/share/icons/Bibata-Modern-Classic; }

echo "==> Configurando greetd"
[[ -f /etc/greetd/config.toml && ! -f /etc/greetd/config.toml.orig ]] && cp /etc/greetd/config.toml /etc/greetd/config.toml.orig
cat > /etc/greetd/config.toml <<'EOF'
[terminal]
vt = 1

[default_session]
command = "start-hyprland -- --config /etc/greetd/hyprland.lua"
user = "greeter"
EOF

echo "==> Desbloqueo automático del llavero (gnome-keyring) al iniciar sesión"
PAM=/etc/pam.d/greetd
if ! grep -q pam_gnome_keyring "$PAM"; then
  cp "$PAM" "$PAM.orig"
  sed -i '/^auth.*include/a auth       optional     pam_gnome_keyring.so' "$PAM"
  sed -i '/^session.*include/a session    optional     pam_gnome_keyring.so auto_start' "$PAM"
fi

# El usuario greeter necesita acceso a la GPU/entrada
usermod -aG video,input greeter 2>/dev/null || true

echo "==> Activando greetd para el próximo arranque"
systemctl enable greetd.service

echo
echo "Listo. Reinicia para ver la pantalla de inicio."
echo "Si algo fallara: Ctrl+Alt+F2, entra con tu usuario y ejecuta:"
echo "    sudo systemctl disable greetd && sudo reboot"
