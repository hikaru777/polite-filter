#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="$HOME/.polite-filter"
SETTINGS_FILE="$HOME/.claude/settings.json"

echo "🎩 polite-filter をインストールします..."

# Check dependencies
if ! command -v jq &> /dev/null; then
  echo "エラー: jq が必要です。brew install jq でインストールしてください。"
  exit 1
fi

if [ -z "${ANTHROPIC_API_KEY:-}" ]; then
  echo "警告: ANTHROPIC_API_KEY が設定されていません。"
  echo "変換に使用するため、環境変数に設定してください。"
fi

# Install scripts
mkdir -p "$INSTALL_DIR/scripts"
cp scripts/polite-filter.sh "$INSTALL_DIR/scripts/"
chmod +x "$INSTALL_DIR/scripts/polite-filter.sh"

# Merge hook config into Claude Code settings
mkdir -p "$HOME/.claude"

if [ -f "$SETTINGS_FILE" ]; then
  # Backup existing settings
  cp "$SETTINGS_FILE" "$SETTINGS_FILE.bak"
  echo "既存の設定をバックアップしました: $SETTINGS_FILE.bak"

  # Merge hooks into existing settings
  existing=$(cat "$SETTINGS_FILE")
  hook_entry='{"type":"command","command":"$HOME/.polite-filter/scripts/polite-filter.sh","timeout":15}'

  # Check if UserPromptSubmit hooks already exist
  if echo "$existing" | jq -e '.hooks.UserPromptSubmit' > /dev/null 2>&1; then
    # Append to existing UserPromptSubmit hooks
    updated=$(echo "$existing" | jq --argjson hook "$hook_entry" \
      '.hooks.UserPromptSubmit += [$hook]')
  else
    # Create hooks.UserPromptSubmit
    updated=$(echo "$existing" | jq --argjson hook "$hook_entry" \
      '.hooks.UserPromptSubmit = [$hook]')
  fi

  echo "$updated" | jq '.' > "$SETTINGS_FILE"
else
  # Create new settings file
  cat > "$SETTINGS_FILE" << 'EOF'
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "type": "command",
        "command": "$HOME/.polite-filter/scripts/polite-filter.sh",
        "timeout": 15
      }
    ]
  }
}
EOF
fi

echo ""
echo "✅ polite-filter のインストールが完了しました！"
echo ""
echo "使い方: Claude Code で普通に会話するだけです。"
echo "暴言を吐いても、エージェントには丁寧な敬語で届きます。"
echo ""
echo "アンインストール: bash $(dirname "$0")/uninstall.sh"
