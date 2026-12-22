#!/usr/bin/env bash
# Wallpaper helper.  wall.sh list | wall.sh apply FILE
set -euo pipefail
cache="${XDG_CACHE_HOME:-$HOME/.cache}/kabuk"
state="${XDG_STATE_HOME:-$HOME/.local/state}/kabuk"
mine="$HOME/Pictures/Wallpapers"
cachy="/usr/share/wallpapers/cachyos-wallpapers"
mkdir -p "$cache/thumbs" "$cache/stills" "$state"

is_live() { [[ "${1,,}" =~ \.(mp4|webm|mkv|mov)$ ]]; }
thumb_of() { printf '%s/thumbs/%s__%s.jpg' "$cache" "$(basename "$(dirname "$1")")" "$(basename "$1")"; }
ff() { ffmpeg -nostdin -v error -y "$@"; }

make_thumb() {
    local t seek=(); t=$(thumb_of "$1")
    [ -s "$t" ] && return 0
    if is_live "$1"; then seek=(-ss 1); fi
    ff "${seek[@]}" -i "$1" -frames:v 1 -threads 2 -q:v 4 \
        -vf "scale=960:540:force_original_aspect_ratio=increase,crop=960:540" "$t.tmp.jpg" && mv "$t.tmp.jpg" "$t" || rm -f "$t.tmp.jpg"
}
# average brightness (0-255) of a crop on a 2560x1440 screen
light() {
    ff -i "$1" -frames:v 1 -vf "scale=2560:1440:force_original_aspect_ratio=increase,crop=2560:1440,crop=$2,format=gray,scale=64:16:flags=area" \
        -f rawvideo - | od -An -v -tu1 | awk '{for(i=1;i<=NF;i++){s+=$i;n++}}END{printf "%d", n?s/n:0}'
}

# Copy picture and colors for the login screen (it can't read your home folder)
greeter="${KABUK_GREETER_DATA:-/var/lib/kabuk-greeter}"
sync_greeter() {
    [ -w "$greeter" ] || return 0
    local f="" live="" colors="$HOME/.config/quickshell/kabuk/colors.json"
    if [ -s "$state/wallpaper.json" ]; then
        live=$(jq -r .live "$state/wallpaper.json"); f=$(jq -r .path "$state/wallpaper.json")
        [ -z "$live" ] || f="$cache/stills/$(basename "$live").jpg"
    fi
    put() { [ -s "$1" ] && ! cmp -s "$1" "$greeter/$2" && install -m644 "$1" "$greeter/.$2.$$" && mv "$greeter/.$2.$$" "$greeter/$2" || true; }
    put "$f" wallpaper; put "$colors" colors.json
}

case "${1:-}" in
sync) sync_greeter ;;
thumb) make_thumb "$2" ;;
list)   # path <tab> thumbnail <tab> pictures|live|cachyos
    files() { find "$1" -maxdepth "$2" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.mov' \) -print0 2>/dev/null | sort -z; }
    { files "$mine" 3; files "$cachy" 1; } | xargs -0 -r -n1 -P6 "$0" thumb || true
    { files "$mine" 3; files "$cachy" 1; } | while IFS= read -r -d '' f; do
        t=$(thumb_of "$f"); [ -s "$t" ] || continue
        kind=pictures; [[ "$f" == "$cachy"/* ]] && kind=cachyos; is_live "$f" && kind=live
        printf '%s\t%s\t%s\n' "$f" "$t" "$kind"
    done ;;
apply)
    f=$(realpath -e "$2"); still="$f"; live=""
    if is_live "$f"; then
        live="$f"; still="$cache/stills/$(basename "$f").jpg"
        [ -s "$still" ] || ff -ss 1 -i "$f" -frames:v 1 -q:v 2 "$still"
    fi
    noctalia msg wallpaper-set "$still" >/dev/null
    jq -n --arg path "$f" --arg live "$live" --argjson top "$(light "$still" 2560:46:0:0)" --argjson clock "$(light "$still" 520:260:1020:200)" \
        '{path:$path, live:$live, topLight:$top, clockLight:$clock}' > "$state/wallpaper.json.tmp"
    mv "$state/wallpaper.json.tmp" "$state/wallpaper.json"; sync_greeter ;;
*) echo "usage: wall.sh list | apply FILE | sync" >&2; exit 2 ;;
esac
