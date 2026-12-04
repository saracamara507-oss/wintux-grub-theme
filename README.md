# WinTux Fullscreen GRUB Theme

![Preview](preview/preview.jpg)

A fullscreen dual-boot GRUB theme: the left hand lights up with **your Linux distribution's logo**, the right hand holds the **Windows** logo. Based on the original *WinTux* artwork by [AlexanderKh](https://github.com/AlexanderKh/wintux-dualboot-fullscreen-grub-theme).

## Features

- 🖥️ Fullscreen 1920×1080 GRUB theme (one image per menu entry)
- 🐧 **44+ Linux distributions** recognized automatically by GRUB class
- 🪟 Windows entry with its own fullscreen artwork
- ⚙️ UEFI firmware settings, Restart and Shutdown icons
- 🌍 **French / English installer** — auto-detects your system language
- ⏱️ Customizable countdown (default 10 s)
- 🧩 Localized labels (French / English packs included)
- 🔄 Fully reversible: `uninstall.sh` restores every modified file

## Screenshots

### One icon per distribution
![Distributions](preview/distros.jpg)

### UEFI, Restart and Shutdown entries
![Extras](preview/extras.jpg)

### Background
![Background](preview/background.jpg)

## Supported distributions

Antergos, Arch Linux (+`arch`), ArcoLinux, Archcraft, Artix, Alpine Linux (+`alpine`), Chakra, Debian, Deepin, Devuan, elementary OS, EndeavourOS, Fedora, Gentoo, Haiku, KaOS, Kali Linux, Korora, Kubuntu, Linux Mint, Lubuntu, Mageia, Manjaro (+aliases), MX Linux, NixOS, Nobara, openSUSE, Parrot OS, Pop!_OS (+`pop`), Regolith, siduction, Solus, SteamOS, SystemRescueCD, Ubuntu, Ubuntu DDE, Void Linux, Xubuntu, Zorin OS, 4MLinux, Android, FreeBSD, macOS — plus a generic **Linux** icon (Tux) for any other distribution.

GRUB picks the icon from the entry's `--class` automatically, so most distros work out of the box.

## Requirements

- Linux with GRUB 2 (UEFI or BIOS)
- A display mode of **1920×1080** (`GRUB_GFXMODE="1920x1080"` in `/etc/default/grub`)
- `python3` (used by the installer to patch GRUB scripts)

## Installation

```bash
git clone https://github.com/saracamara507-oss/wintux-grub-theme.git
cd wintux-grub-theme
sudo ./install.sh
```

The installer will:

1. Copy the theme to `/boot/grub/themes/wintux`
2. Select the French or English pack based on your system locale
3. Patch `/etc/grub.d/10_linux` and `30_uefi-firmware` so the *Advanced options* submenu and *UEFI Firmware Settings* entries get their icons (backups: `*.wintux.bak`)
4. Set `GRUB_THEME` in `/etc/default/grub` (backup created)
5. Optionally add **Restart** and **Shutdown** entries
6. Run `update-grub`

### Options

```bash
sudo ./install.sh --lang fr     # force French
sudo ./install.sh --lang en     # force English
sudo ./install.sh --power       # add Restart/Shutdown entries without asking
sudo ./install.sh --no-power    # skip power entries
```

### Uninstall

```bash
sudo ./uninstall.sh
```

Restores the patched files from backups and removes the theme.

## Customization

- **Countdown duration**: edit `GRUB_TIMEOUT` in `/etc/default/grub`, then `sudo update-grub`
- **Help line / language**: edit `theme.txt` in `/boot/grub/themes/wintux/`
- **Labels**: each icon has its label baked in; the `theme/icons/lang/{fr,en}/` folders contain the localized versions

## How it works

The theme exploits the GRUB `boot_menu` fullscreen trick: every menu item draws a 1920×1080 icon (`icons/<class>.png`), while the item title is drawn small in the corner. GRUB resolves the icon from the entry classes in order (`--class ubuntu --class gnu-linux --class os` → `icons/ubuntu.png`), which is why per-distribution icons work automatically.

## Credits

- **WinTux artwork**: [AlexanderKh](https://github.com/AlexanderKh/wintux-dualboot-fullscreen-grub-theme) — original fullscreen dualboot theme (upstream license: unspecified)
- **Distribution logos**: [grub2-themes](https://github.com/vinceliuice/grub2-themes) by vinceliuice (GPL-3.0)
- **Fonts**: DejaVu Sans, Cousine, Terminus (see their respective licenses)
- All distribution logos are trademarks of their respective owners, used here for identification purposes only.

## License

This project is licensed under the **GNU General Public License v3.0** — see [LICENSE](LICENSE).

> Note: the original WinTux artwork comes from an upstream repository without an explicit license. If you are the original author and would like different attribution or removal, please open an issue.

---

## 🇫🇷 Version française

Thème GRUB plein écran pour dual-boot : la main gauche s'allume avec le logo de **votre distribution Linux**, la main droite tient le logo **Windows**.

- **44+ distributions** reconnues automatiquement
- Entrées UEFI, Redémarrer et Éteindre avec leurs icônes
- **Installeur français/anglais** (détection automatique de la langue du système)
- Compte à rebours personnalisable, désinstallation complète fournie

### Installation

```bash
git clone https://github.com/saracamara507-oss/wintux-grub-theme.git
cd wintux-grub-theme
sudo ./install.sh
```

Options : `--lang fr`, `--lang en`, `--power`, `--no-power`. Désinstallation : `sudo ./uninstall.sh`.
