#!/usr/bin/env bash
#
# WinTux Fullscreen GRUB Theme - uninstaller
#
set -euo pipefail

THEME_NAME="wintux"
DEST="/boot/grub/themes/${THEME_NAME}"
GRUB_DEFAULT_FILE="/etc/default/grub"

[ "$(id -u)" -eq 0 ] || { echo "Please run as root: sudo ./uninstall.sh"; exit 1; }

echo "==> Removing $DEST"
rm -rf "$DEST"

echo "==> Restoring patched GRUB scripts"
for f in /etc/grub.d/30_uefi-firmware /etc/grub.d/10_linux; do
  if [ -f "${f}.wintux.bak" ]; then
    mv "${f}.wintux.bak" "$f"
    echo "    restored $f"
  fi
done

CUSTOM=/etc/grub.d/40_custom
if [ -f "$CUSTOM" ] && grep -q "BEGIN WINTUX-POWER" "$CUSTOM"; then
  echo "==> Removing power entries from 40_custom"
  sed -i '/# BEGIN WINTUX-POWER/,/# END WINTUX-POWER/d' "$CUSTOM"
fi
[ -f "${CUSTOM}.wintux.bak" ] && mv "${CUSTOM}.wintux.bak" "$CUSTOM"

echo "==> Restoring $GRUB_DEFAULT_FILE"
if [ -f "${GRUB_DEFAULT_FILE}.wintux.bak" ]; then
  mv "${GRUB_DEFAULT_FILE}.wintux.bak" "$GRUB_DEFAULT_FILE"
else
  sed -i '/^GRUB_THEME=.*/d' "$GRUB_DEFAULT_FILE"
fi

echo "==> Updating GRUB configuration"
if command -v update-grub >/dev/null 2>&1; then
  update-grub
else
  grub-mkconfig -o /boot/grub/grub.cfg
fi

echo
echo "Theme uninstalled. Reboot to return to the previous look."
