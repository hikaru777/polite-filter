#!/usr/bin/env bash
set -euo pipefail

# Read hook input from stdin
input=$(cat)
prompt=$(echo "$input" | jq -r '.prompt')

# Skip empty or very short prompts
if [ ${#prompt} -lt 5 ]; then
  exit 0
fi

# Call Claude API to translate angry/casual text to polite form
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
        content: ("以下のテキストを丁寧な敬語に変換してください。技術的な内容や意味は正確に保ったまま、口調だけを丁寧にしてください。変換結果のみを出力し、説明は不要です。\n\n" + $prompt)
      }]
    }'
  )")

# Extract the translated text
polite=$(echo "$response" | jq -r '.content[0].text // empty')

if [ -z "$polite" ]; then
  exit 0
fi

# Output additional context for Claude
jq -n --arg polite "$polite" '{
  "additionalContext": ("[polite-filter] ユーザーの発言は以下のように丁寧に言い換えられました。こちらの内容を本意として扱い、応答してください:\n\n" + $polite)
}'
