#!/bin/bash
# フォーカス中はオレンジ(JankyBorders と同じ色)、もう一方の画面に表示中は薄い白、それ以外は背景なし
focused=${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}
visible=$(aerospace list-workspaces --monitor all --visible)

args=()
for sid in 1 2 3 4 5 6 7 8 9; do
  if [ "$sid" = "$focused" ]; then
    args+=(--set "ws.$sid" background.drawing=on background.color=0xffff9e3b icon.color=0xff1e1e2e)
  elif grep -qx "$sid" <<<"$visible"; then
    args+=(--set "ws.$sid" background.drawing=on background.color=0x55ffffff icon.color=0xffffffff)
  else
    args+=(--set "ws.$sid" background.drawing=off icon.color=0x99ffffff)
  fi
done
sketchybar "${args[@]}"
