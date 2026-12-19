#!/bin/bash
# pmset の「100%; charged」から残量を取り、電源につながっていれば ⚡ を付ける
batt=$(pmset -g batt)
percent=$(grep -Eo '[0-9]+%' <<<"$batt" | head -1)
[ -z "$percent" ] && exit 0
grep -q "AC Power" <<<"$batt" && percent="⚡$percent"
sketchybar --set "$NAME" label="$percent"
