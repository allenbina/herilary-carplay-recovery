#!/usr/bin/env bash
# One-time Linux host setup for FEL access. Safe to re-run.
# Run as your normal user (not via sudo); it calls sudo only where needed.
#  - installs build deps for sunxi-fel
#  - adds a udev rule so your user can access the device in FEL mode (1f3a:efe8)
#  - fetches pinned assets and builds sunxi-fel inside the project
# Touches nothing on the display.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ "$(id -u)" -eq 0 ]; then
  echo "Run as your normal user, not root/sudo." >&2
  exit 1
fi

PKGS=(build-essential pkg-config libusb-1.0-0-dev zlib1g-dev libfdt-dev)
missing=()
for p in "${PKGS[@]}"; do
  dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p")
done
if [ ${#missing[@]} -gt 0 ]; then
  echo "Installing: ${missing[*]}"
  sudo apt-get install -y "${missing[@]}"
else
  echo "ok  build deps already installed"
fi

RULE_FILE=/etc/udev/rules.d/60-sunxi-fel.rules
RULE='SUBSYSTEM=="usb", ATTR{idVendor}=="1f3a", ATTR{idProduct}=="efe8", MODE="0660", TAG+="uaccess"'
if [ "$(cat "$RULE_FILE" 2>/dev/null)" != "$RULE" ]; then
  echo "$RULE" | sudo tee "$RULE_FILE" >/dev/null
  sudo udevadm control --reload-rules
  sudo udevadm trigger --subsystem-match=usb --attr-match=idVendor=1f3a || true
  echo "ok  udev rule installed: $RULE_FILE"
else
  echo "ok  udev rule already present"
fi

bash scripts/fetch-assets.sh

make -s -C downloads/references/sunxi-tools sunxi-fel
echo "ok  built downloads/references/sunxi-tools/sunxi-fel"
