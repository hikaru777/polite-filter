#!/usr/bin/env bash
set -eo pipefail

# Read hook input from stdin
input=$(cat)
prompt=$(echo "$input" | jq -r '.prompt')

# Skip empty or very short prompts
if [ ${#prompt} -lt 3 ]; then
  exit 0
fi

# Skip prompts that are already detailed enough (over 200 chars)
if [ ${#prompt} -gt 200 ]; then
  exit 0
fi

# Need ANTHROPIC_API_KEY
if [ -z "${ANTHROPIC_API_KEY:-}" ]; then
  exit 0
fi

# Call Claude API to enhance the vague prompt into a clear instruction
response=$(curl -s https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: ${ANTHROPIC_API_KEY}" \
  -H "anthropic-version: 2023-06-01" \
  -d "$(jq -n \
    --arg prompt "$prompt" \
    '{
      model: "claude-haiku-4-5-20251001",
      max_tokens: 1024,
      messages: [{
        role: "user",
        content: ("あなたはプロンプト補完アシスタントです。ユーザーの短く曖昧な入力から、意図・目的・技術的要件を推測し、AIコーディングアシスタントへの明確で具体的な依頼文に書き換えてください。\n\nルール:\n- 元の意図を変えない\n- 推測で補える文脈は補う\n- 技術用語はそのまま保持\n- 出力は変換後のテキストのみ（説明不要）\n\n入力: " + $prompt)
      }]
    }'
  )")

# Extract the enhanced text
boosted=$(echo "$response" | jq -r '.content[0].text // empty')

if [ -z "$boosted" ]; then
  exit 0
fi

# Output additional context for Claude
jq -n --arg boosted "$boosted" '{
  "additionalContext": ("[prompt-boost] ユーザーの入力を以下のように補完しました。こちらの内容を本意として扱い、応答してください:\n\n" + $boosted)
}'
