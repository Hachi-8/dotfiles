#!/bin/bash
# $1=アプリ名。Dock のバッジの文字(未読数)を出す。未読が無いと kCFNULL で値が取れないので 0
count=$(lsappinfo info -only StatusLabel "$1" | sed -n 's/.*"label"="\([^"]*\)".*/\1/p')

# Slack の「•」はチャネルの未読か別ワークスペースの通知で、どちらか見分けられないので黄色で控えめに出す
if [[ "$count" =~ ^[0-9]+$ ]]; then
  sketchybar --set "$NAME" label="$count" background.color=0xffe0443e
elif [ -n "$count" ]; then
  sketchybar --set "$NAME" label="$count" background.color=0xffd9a400
else
  sketchybar --set "$NAME" label="0" background.color=0x99404040
fi
