#!/usr/bin/env bash
# Installs the sync for this user, and the Dolphin plugin system-wide (that one step asks for sudo).
set -euo pipefail
cd "$(dirname "$0")"
[ "$(id -u)" != 0 ] || { echo "Run this as your own user, not with sudo."; exit 1; }
for c in python3 inotifywait notify-send g++ pkg-config update-mime-database xdg-mime; do
  command -v "$c" >/dev/null || { echo "Missing: $c (see Requirements in README.md)"; exit 1; }
done
[ -x "$HOME/.local/bin/proton-drive" ] || { echo "Put Proton's CLI at ~/.local/bin/proton-drive first (see README.md)"; exit 1; }
"$HOME/.local/bin/proton-drive" filesystem list /my-files >/dev/null 2>&1 || { echo "Sign in first: ~/.local/bin/proton-drive auth login"; exit 1; }

dolphin/build.sh
install -Dm755 protondrive-sync "$HOME/.local/bin/protondrive-sync"
install -Dm644 data/protondrive-placeholder.xml "$HOME/.local/share/mime/packages/protondrive-placeholder.xml"
install -Dm644 data/protondrive-sync.service "$HOME/.config/systemd/user/protondrive-sync.service"
mkdir -p "$HOME/.local/share/applications"
sed "s#@HOME@#$HOME#g" data/protondrive-open.desktop.in > "$HOME/.local/share/applications/protondrive-open.desktop"
update-mime-database "$HOME/.local/share/mime"
xdg-mime default protondrive-open.desktop application/x-protondrive-placeholder 2>/dev/null
if command -v kbuildsycoca6 >/dev/null; then kbuildsycoca6 >/dev/null 2>&1 || true; fi

plugin=/usr/lib/qt6/plugins/kf6/overlayicon/protondriveoverlay.so
cmp -s dolphin/protondriveoverlay.so "$plugin" || sudo install -Dm755 dolphin/protondriveoverlay.so "$plugin"

systemctl --user daemon-reload
systemctl --user reenable protondrive-sync
systemctl --user restart protondrive-sync
echo "Installed. Close every Dolphin window and open it again to see the checks."
