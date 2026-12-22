#!/usr/bin/env bash
# Ayarlari geri yukler.  Kullanim: bash geri-yukle.sh   (sudo ile DEGIL)
set -euo pipefail
[ "$(id -u)" -ne 0 ] || { echo "sudo ile degil, normal kullanici olarak calistir."; exit 1; }
here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
if [ -z "${SKIP_PACKAGES:-}" ]; then
    sudo pacman -S --needed hyprland uwsm noctalia noctalia-greeter quickshell cava jq ffmpeg kitty \
        ttf-material-symbols-variable adwaita-fonts qt6-multimedia qt6-multimedia-ffmpeg
fi
old="$HOME/eski-ayarlar-$(date +%Y%m%d-%H%M%S)"
while read -r p; do
    [ -e "$here/home/$p" ] || continue
    if [ -e "$HOME/$p" ]; then mkdir -p "$old/$(dirname "$p")"; mv "$HOME/$p" "$old/$p"; fi
    mkdir -p "$HOME/$(dirname "$p")"; cp -r "$here/home/$p" "$HOME/$p"
done < "$here/dosyalar.txt"
name=$(id -un)
printf '{ "user": "%s", "name": "%s", "session": "hyprland-uwsm" }\n' "$name" "${name^}" > "$HOME/.config/kabuk-greeter/ui/config.json"
echo "Bitti. Oturumu kapatip Hyprland'e yeniden gir."
echo "Giris ekrani icin: sudo ~/.config/kabuk-greeter/install.sh"
