#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="$HOME/.prompt-boost"
SETTINGS_FILE="$HOME/.claude/settings.json"

echo "🚀 prompt-boost をインストールします..."

# Check dependencies
if ! command -v jq &> /dev/null; then
  echo "エラー: jq が必要です。brew install jq でインストールしてください。"
  exit 1
fi

if [ -z "${ANTHROPIC_API_KEY:-}" ]; then
  echo "警告: ANTHROPIC_API_KEY が設定されていません。"
  echo "補完処理に使用するため、環境変数に設定してください。"
fi

# Install scripts
mkdir -p "$INSTALL_DIR/scripts"
cp scripts/prompt-boost.sh "$INSTALL_DIR/scripts/"
chmod +x "$INSTALL_DIR/scripts/prompt-boost.sh"

# Merge hook config into Claude Code settings
mkdir -p "$HOME/.claude"

if [ -f "$SETTINGS_FILE" ]; then
  # Backup existing settings
  cp "$SETTINGS_FILE" "$SETTINGS_FILE.bak"
  echo "既存の設定をバックアップしました: $SETTINGS_FILE.bak"

  # Merge hooks into existing settings
  existing=$(cat "$SETTINGS_FILE")
  hook_entry='{"hooks":[{"type":"command","command":"$HOME/.prompt-boost/scripts/prompt-boost.sh","timeout":15}]}'

  # Check if UserPromptSubmit hooks already exist
  if echo "$existing" | jq -e '.hooks.UserPromptSubmit' > /dev/null 2>&1; then
    updated=$(echo "$existing" | jq --argjson hook "$hook_entry" \
      '.hooks.UserPromptSubmit += [$hook]')
  else
    updated=$(echo "$existing" | jq --argjson hook "$hook_entry" \
      '.hooks.UserPromptSubmit = [$hook]')
  fi

  echo "$updated" | jq '.' > "$SETTINGS_FILE"
else
  cat > "$SETTINGS_FILE" << 'EOF'
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$HOME/.prompt-boost/scripts/prompt-boost.sh",
            "timeout": 15
          }
        ]
      }
    ]
  }
}
EOF
fi

echo ""
echo "✅ prompt-boost のインストールが完了しました！"
echo ""
echo "使い方: Claude Code で普通に会話するだけです。"
echo "短い指示でも、AIに明確な依頼として届きます。"
echo ""
echo "アンインストール: bash $(dirname "$0")/uninstall.sh"
