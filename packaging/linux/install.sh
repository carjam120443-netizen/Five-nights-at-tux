#!/usr/bin/env sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
APP_DIR="$HOME/.local/share/five-nights-at-tux"
DESKTOP_DIR="$HOME/.local/share/applications"

if [ ! -f "$SCRIPT_DIR/FiveNightsAtTux.x86_64" ]; then
    echo "Game executable not found beside this installer."
    echo "Extract the complete Linux package before running install.sh."
    exit 1
fi

mkdir -p "$APP_DIR" "$DESKTOP_DIR"
install -m 755 "$SCRIPT_DIR/FiveNightsAtTux.x86_64" "$APP_DIR/FiveNightsAtTux"
cat > "$DESKTOP_DIR/five-nights-at-tux.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Five Nights at Tux
Comment=PS1-inspired GNU/Linux mascot survival horror
Exec=$APP_DIR/FiveNightsAtTux
Terminal=false
Categories=Game;
EOF

echo "Five Nights at Tux installed for this user."
echo "Launch it from your desktop environment's application menu."
