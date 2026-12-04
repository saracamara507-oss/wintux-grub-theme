#!/usr/bin/env bash
#
# WinTux Fullscreen GRUB Theme - installer
# https://github.com/<your-username>/wintux-grub-theme
#
# Usage:
#   sudo ./install.sh                  # auto language, asks about power entries
#   sudo ./install.sh --lang en        # force English
#   sudo ./install.sh --lang fr        # force French
#   sudo ./install.sh --power          # add Restart/Shutdown entries
#   sudo ./install.sh --no-power       # do not add them
#
set -euo pipefail

THEME_NAME="wintux"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="/boot/grub/themes/${THEME_NAME}"
GRUB_DEFAULT_FILE="/etc/default/grub"

LANG_CODE=""
POWER_MODE="ask"

usage() {
  cat <<'EOF'
WinTux Fullscreen GRUB Theme - installer

Options:
  --lang fr|en     Force theme language (default: auto-detect from system)
  --power          Add "Restart" and "Shutdown" entries to the GRUB menu
  --no-power       Do not add power entries
  -h, --help       Show this help

Uninstall with: sudo ./uninstall.sh
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --lang)      LANG_CODE="${2:-}"; shift 2;;
    --lang=*)    LANG_CODE="${1#*=}"; shift;;
    --power)     POWER_MODE="yes"; shift;;
    --no-power)  POWER_MODE="no"; shift;;
    -h|--help)   usage; exit 0;;
    *) echo "Unknown option: $1"; usage; exit 1;;
  esac
done

[ "$(id -u)" -eq 0 ] || { echo "Please run as root: sudo ./install.sh"; exit 1; }
[ -d /boot/grub ] || { echo "Error: /boot/grub not found. Is GRUB installed?"; exit 1; }

detect_lang() {
  local loc="${LC_ALL:-${LANG:-}}"
  if [ -z "$loc" ] && [ -f /etc/default/locale ]; then
    loc="$(grep -E '^(LANG|LC_ALL)=' /etc/default/locale 2>/dev/null | head -1 | cut -d= -f2 | tr -d '"')"
  fi
  case "$loc" in
    fr*) echo "fr";;
    *)   echo "en";;
  esac
}

[ -n "$LANG_CODE" ] || LANG_CODE="$(detect_lang)"
case "$LANG_CODE" in
  fr) ;; en) ;; *) echo "Unsupported language '$LANG_CODE' (use fr or en)."; exit 1;;
esac

if [ "$LANG_CODE" = "fr" ]; then
  RESTART_LABEL="Redémarrer"
  SHUTDOWN_LABEL="Éteindre"
else
  RESTART_LABEL="Restart"
  SHUTDOWN_LABEL="Shutdown"
fi

echo "==> Installing theme (language: $LANG_CODE) to $DEST"
rm -rf "$DEST"
mkdir -p "$DEST"
cp -r "$SRC_DIR/theme/." "$DEST/"

# Select localized theme + icons
cp "$DEST/theme.txt.$LANG_CODE" "$DEST/theme.txt"
cp "$DEST/icons/lang/$LANG_CODE/"*.png "$DEST/icons/"

echo "==> Patching GRUB scripts for icon classes (backups *.wintux.bak)"
python3 - <<'PYEOF'
import os

def patch(path, old, new, marker):
    if not os.path.exists(path):
        return
    s = open(path).read()
    if marker in s:
        return
    if old not in s:
        print(f"    ! pattern not found in {path}, skipping")
        return
    if not os.path.exists(path + ".wintux.bak"):
        open(path + ".wintux.bak", "w").write(s)
    open(path, "w").write(s.replace(old, new, 1))
    print(f"    patched {path}")

patch("/etc/grub.d/30_uefi-firmware",
      "menuentry '$LABEL' \\$menuentry_id_option",
      "menuentry '$LABEL' --class efi \\$menuentry_id_option",
      "--class efi")

patch("/etc/grub.d/10_linux",
      "\\$menuentry_id_option 'gnulinux-advanced-",
      "--class gnu-linux-adv \\$menuentry_id_option 'gnulinux-advanced-",
      "--class gnu-linux-adv")
PYEOF

echo "==> Setting GRUB_THEME in $GRUB_DEFAULT_FILE"
[ -f "${GRUB_DEFAULT_FILE}.wintux.bak" ] || cp "$GRUB_DEFAULT_FILE" "${GRUB_DEFAULT_FILE}.wintux.bak"
if grep -q '^GRUB_THEME=' "$GRUB_DEFAULT_FILE"; then
  sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"$DEST/theme.txt\"|" "$GRUB_DEFAULT_FILE"
else
  printf '\nGRUB_THEME="%s"\n' "$DEST/theme.txt" >> "$GRUB_DEFAULT_FILE"
fi

if [ "$POWER_MODE" = "ask" ]; then
  if [ -t 0 ]; then
    read -r -p "Add 'Restart' and 'Shutdown' entries to the GRUB menu? [y/N] " ans
    case "$ans" in y|Y|yes|YES) POWER_MODE="yes";; *) POWER_MODE="no";; esac
  else
    POWER_MODE="no"
  fi
fi

if [ "$POWER_MODE" = "yes" ]; then
  echo "==> Adding power entries to /etc/grub.d/40_custom"
  CUSTOM=/etc/grub.d/40_custom
  [ -f "$CUSTOM" ] || { printf '#!/bin/sh\nexec tail -n +3 $0\n' > "$CUSTOM"; chmod +x "$CUSTOM"; }
  [ -f "${CUSTOM}.wintux.bak" ] || cp "$CUSTOM" "${CUSTOM}.wintux.bak"
  if ! grep -q "BEGIN WINTUX-POWER" "$CUSTOM"; then
    cat >> "$CUSTOM" <<EOF

# BEGIN WINTUX-POWER
menuentry "$RESTART_LABEL" --class restart {
	reboot
}
menuentry "$SHUTDOWN_LABEL" --class shutdown {
	halt
}
# END WINTUX-POWER
EOF
    chmod +x "$CUSTOM"
  fi
fi

echo "==> Updating GRUB configuration"
if command -v update-grub >/dev/null 2>&1; then
  update-grub
else
  grub-mkconfig -o /boot/grub/grub.cfg
fi

echo
echo "Done! Reboot to see the theme."
echo "To uninstall: sudo ./uninstall.sh"
