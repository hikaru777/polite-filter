#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="$HOME/.prompt-boost"
SETTINGS_FILE="$HOME/.claude/settings.json"

echo "prompt-boost をアンインストールします..."

# Remove installed scripts
if [ -d "$INSTALL_DIR" ]; then
  rm -rf "$INSTALL_DIR"
  echo "スクリプトを削除しました。"
fi

# Remove hook from settings
if [ -f "$SETTINGS_FILE" ]; then
  updated=$(cat "$SETTINGS_FILE" | jq '
    if .hooks.UserPromptSubmit then
      .hooks.UserPromptSubmit |= map(
        .hooks |= map(select(.command != "$HOME/.prompt-boost/scripts/prompt-boost.sh"))
        | select(.hooks | length > 0)
      )
      | if .hooks.UserPromptSubmit == [] then del(.hooks.UserPromptSubmit) else . end
      | if .hooks == {} then del(.hooks) else . end
    else . end
  ')
  echo "$updated" | jq '.' > "$SETTINGS_FILE"
  echo "設定からフックを削除しました。"
fi

echo ""
echo "✅ アンインストール完了。"
