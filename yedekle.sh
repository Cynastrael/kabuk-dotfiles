#!/usr/bin/env bash
# Ayarlari bu depoya kopyalar, kaydeder ve GitHub'a gonderir.  Kullanim: ./yedekle.sh ["ne degisti"]
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
while read -r p; do
    [ -e "$HOME/$p" ] || continue
    rm -rf "home/$p"; mkdir -p "home/$(dirname "$p")"; cp -r "$HOME/$p" "home/$p"
done < dosyalar.txt
git add -A
if grep -rIlE 'gh[pousr]_[A-Za-z0-9]{30,}|github_pat_|BEGIN [A-Z ]*PRIVATE KEY|(password|passwd|token|secret|api_?key)["'"'"' ]*[:=] *["'"'"'][^"'"'"' ]{4,}' home; then
    echo "Yukaridaki dosyalarda gizli bilgi olabilir, gondermedim."; git reset -q; exit 1
fi
git diff --cached --quiet && { echo "Degisiklik yok."; exit 0; }
git commit -qm "${1:-Ayarlar guncellendi $(date +%F\ %H:%M)}"
if git remote get-url origin >/dev/null 2>&1; then git push -q && echo "GitHub'a gonderildi."; else echo "Kaydedildi (GitHub baglantisi yok)."; fi
