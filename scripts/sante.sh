#!/usr/bin/env bash
# sante.sh — état de santé rapide d'un poste Linux.
# Usage : ./scripts/sante.sh
set -uo pipefail

section() { printf '\n## %s\n\n' "$1"; }

echo "# Santé du système — $(hostname) — $(date '+%Y-%m-%d %H:%M')"

section "Charge et mémoire"
uptime
free -h | awk 'NR==1 || /Mem|Swap/'

section "Disques"
df -h --output=source,size,used,avail,pcent,target -x tmpfs -x devtmpfs 2>/dev/null

section "SMART"
if command -v smartctl >/dev/null 2>&1; then
  for d in /dev/nvme?n1 /dev/sd?; do
    [ -b "$d" ] || continue
    printf '%s : ' "$d"
    smartctl -H "$d" 2>/dev/null | awk -F': ' '/overall-health|SMART overall-health/{print $2; found=1} END{if(!found) print "n/a (sudo requis)"}'
  done
else
  echo "smartctl absent (paquet smartmontools)."
fi

section "Services en échec"
failed=$(systemctl --failed --no-legend --plain 2>/dev/null)
[ -n "$failed" ] && echo "$failed" || echo "aucun"

section "Timers actifs"
systemctl list-timers --all --no-pager 2>/dev/null | head -n 12

section "Mises à jour en attente"
if command -v checkupdates >/dev/null 2>&1; then
  n=$(checkupdates 2>/dev/null | wc -l)
  echo "$n paquet(s) en attente"
elif command -v pacman >/dev/null 2>&1; then
  echo "checkupdates absent (paquet pacman-contrib) ; pacman -Qu :"
  pacman -Qu 2>/dev/null | wc -l | xargs echo "paquet(s) :"
else
  echo "gestionnaire non reconnu"
fi

section "Erreurs récentes (priorité >= err, 24 h)"
journalctl -p err --since "24 hours ago" --no-pager 2>/dev/null | tail -n 15 || echo "journal inaccessible"

section "Audit Lynis"
if command -v lynis >/dev/null 2>&1; then
  echo "lancer : sudo lynis audit system"
else
  echo "lynis absent (paquet lynis)."
fi
