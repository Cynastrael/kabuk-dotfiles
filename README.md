# Kabuk

> 🤖 **Made by AI**: the code was written by Claude in [Claude Code](https://claude.com/claude-code), from my ideas and feedback.

A custom desktop shell for Hyprland on CachyOS, made with [Quickshell](https://quickshell.org).
Transparent bar, app launcher, control panel, notifications, wallpaper picker, power menu,
shortcut list, liquid glass taskbar, sound-reactive bars and a matching login screen.
Colors come from the wallpaper through [Noctalia](https://noctalia.dev), which also handles the lock screen.

![Menus opening and colors following the wallpaper](screenshots/demo.gif)

## Screenshots

![Desktop](screenshots/desktop.jpg)

| Launcher | Control panel |
|---|---|
| ![Launcher](screenshots/launcher.jpg) | ![Control panel](screenshots/panel.jpg) |
| **Wallpaper picker** | **Keyboard shortcuts** |
| ![Wallpaper picker](screenshots/wallpaper.jpg) | ![Keyboard shortcuts](screenshots/shortcuts.jpg) |
| **Power menu** | **Login screen** |
| ![Power menu](screenshots/power.jpg) | ![Login screen](screenshots/login.jpg) |

Wallpapers shown: Johannes Plenio, Ken Cheung and Daniel Leone, all on Unsplash.

## Files

- `yedekle.sh`: copy the current settings here, commit and push
- `geri-yukle.sh`: put them back on a fresh install (existing settings are moved, not deleted)
- `dosyalar.txt`: what is included

Wallpapers are not included, they belong to their makers:
<https://github.com/apolloKapa/wallpapers>. Put them in `~/Pictures/Wallpapers`.

`Super + K` lists every shortcut.

## Before you use it

These are my personal settings, so read the scripts first. You will probably want to change:

- `home/.config/hypr/config/monitors.lua`: set for a 2560x1440 screen at 240 Hz
- The login screen (`home/.config/kabuk-greeter`): optional, replaces the greetd login command and keeps
  Noctalia's greeter as a fallback. Undo it with `sudo ~/.config/kabuk-greeter/install.sh uninstall`.

## License

The shell (`home/.config/quickshell/kabuk`), the login screen (`home/.config/kabuk-greeter`) and the scripts are
under the [GNU GPL, version 3 or later](LICENSE).

The settings in `home/.config/hypr`, `home/.config/noctalia` and `home/.config/kitty` started from the CachyOS defaults
([cachyos-hypr-noctalia](https://github.com/cachyos/cachyos-hypr-noctalia), whose package is marked GPL-1.0-only)
and stay under that project's license. The photos in the screenshots belong to their photographers.
