#!/usr/bin/env bash
# CPU % and memory of a process, once a second.
# Usage: proc-sample.sh PID [SECONDS]   (default 30)
# Prints: second, cpu%, rss MB; then min/max/avg and, on macOS, the footprint.
set -euo pipefail
pid=${1:?usage: proc-sample.sh PID [SECONDS]}
secs=${2:-30}
sum=0; n=0; max=0; min=100000
for ((i = 1; i <= secs; i++)); do
    kill -0 "$pid" 2>/dev/null || break
    read -r cpu rss < <(ps -o %cpu=,rss= -p "$pid")
    mb=$((rss / 1024))
    printf '%3ds  cpu %6.1f%%  rss %6d MB\n' "$i" "$cpu" "$mb"
    sum=$(awk -v a="$sum" -v b="$cpu" 'BEGIN{print a+b}')
    max=$(awk -v a="$max" -v b="$cpu" 'BEGIN{print (b>a)?b:a}')
    min=$(awk -v a="$min" -v b="$cpu" 'BEGIN{print (b<a)?b:a}')
    n=$((n + 1))
    sleep 1
done
((n > 0)) && awk -v s="$sum" -v n="$n" -v mx="$max" -v mn="$min" 'BEGIN{printf "cpu avg %.1f%%  min %.1f%%  max %.1f%%  over %ds\n", s/n, mn, mx, n}'
if command -v footprint >/dev/null 2>&1 && kill -0 "$pid" 2>/dev/null; then
    footprint "$pid" 2>/dev/null | grep -m1 Footprint || true
fi
