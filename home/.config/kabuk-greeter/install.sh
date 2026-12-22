#!/bin/bash
# sudo ./install.sh            put the kabuk login screen in place
# sudo ./install.sh uninstall  go back to Noctalia's login screen
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Run it with sudo."; exit 1; }
here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
conf=/etc/greetd/config.toml; saved=/etc/greetd/config.toml.before-kabuk
old='command = "/usr/bin/noctalia-greeter-session"'
new='command = "env NOCTALIA_GREETER_BIN=/usr/local/bin/kabuk-greeter /usr/bin/noctalia-greeter-session"'

if [ "${1:-}" = uninstall ]; then
    [ -f "$saved" ] && cp -p "$saved" "$conf"
    rm -rf /usr/local/share/kabuk-greeter /usr/local/bin/kabuk-greeter /var/lib/kabuk-greeter
    echo "Removed. Noctalia's login screen is back from the next login."; exit 0
fi
user="${SUDO_USER:?run it with sudo from your own account}"
home=$(getent passwd "$user" | cut -d: -f6)
grep -qxF "$old" "$conf" || grep -qxF "$new" "$conf" || { echo "Unexpected $conf, nothing changed."; exit 1; }

install -d -m755 /usr/local/share/kabuk-greeter
install -m644 "$here"/ui/shell.qml "$here"/ui/config.json /usr/local/share/kabuk-greeter/
install -Dm755 "$here/kabuk-greeter" /usr/local/bin/kabuk-greeter
# Only pictures and colors: your shell keeps these up to date, the login screen just reads them
install -d -m755 -o "$user" -g "$(id -gn "$user")" /var/lib/kabuk-greeter
runuser -u "$user" -- env HOME="$home" "$home/.config/quickshell/kabuk/wall.sh" sync || echo "(wallpaper is copied at the next change)"

[ -f "$saved" ] || cp -p "$conf" "$saved"
tmp=$(mktemp); awk -v o="$old" -v n="$new" '$0 == o { print n; next } { print }' "$conf" > "$tmp"
grep -qxF "$new" "$tmp" && install -m644 "$tmp" "$conf"; rm -f "$tmp"
echo "Installed. You will see it at the next login or restart."
grep '^command' "$conf"; ls -l /var/lib/kabuk-greeter
