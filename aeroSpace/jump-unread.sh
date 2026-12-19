#!/bin/bash
# 未読(数字のバッジ。無ければ Slack の「•」)がある Teams / Slack のウィンドウへ移る。両方未読なら、今いない方へ移る(押すたびに交互になる)
# AeroSpace から呼ばれると PATH に Homebrew が入らないので絶対パスで呼ぶ
AS=/opt/homebrew/bin/aerospace

unread=()
dotted=()
for app in "Microsoft Teams:com.microsoft.teams2" "Slack:com.tinyspeck.slackmacgap"; do
  label=$(lsappinfo info -only StatusLabel "${app%%:*}")
  if grep -q '"label"="[0-9]' <<<"$label"; then
    unread+=("${app#*:}")
  elif grep -q '"label"="[^"]' <<<"$label"; then
    dotted+=("${app#*:}")
  fi
done
# 数字の通知がどこにも無いときだけ「•」のアプリへ移る
[ ${#unread[@]} -eq 0 ] && unread=("${dotted[@]}")
[ ${#unread[@]} -eq 0 ] && exit 0

current=$($AS list-windows --focused --format '%{app-bundle-id}')
target=${unread[0]}
[ "$target" = "$current" ] && [ ${#unread[@]} -gt 1 ] && target=${unread[1]}

window=$($AS list-windows --monitor all --app-bundle-id "$target" --format '%{window-id}' | head -1)
[ -n "$window" ] && $AS focus --window-id "$window"
