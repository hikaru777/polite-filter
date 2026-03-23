# prompt-boost

言葉足らずでも、AIにちゃんと伝わる。

Claude Code の [Hooks](https://docs.anthropic.com/en/docs/claude-code/hooks) を使って、曖昧な入力を具体的な指示に自動補完します。

## Demo

```
You:  ログイン直して
      ↓ prompt-boost
Claude sees:  ログイン機能に不具合が発生しているようです。エラーの原因を調査し、
              認証フローの修正をお願いいたします。関連するテストも確認してください。
```

## Install

```bash
git clone https://github.com/hikaru777/prompt-boost.git
cd prompt-boost
bash install.sh
```

**必要なもの:**
- [jq](https://jqlang.github.io/jq/) (`brew install jq`)
- `ANTHROPIC_API_KEY` 環境変数（補完処理に使用）

## How it works

1. Claude Code にプロンプトを送信すると `UserPromptSubmit` Hook が発火
2. Hook スクリプトが Claude Haiku API を呼び出し、入力を具体的な指示に補完
3. 補完後のテキストが `additionalContext` として Claude に渡される
4. Claude は補完された明確な指示に基づいて応答する

```
User Input → Hook → Claude Haiku (enhance) → additionalContext → Claude
```

- 200文字以上の入力はスキップ（既に十分具体的と判断）
- 補完コストはユーザー自身の API キーで賄われます（Haiku: 1回あたり数円以下）

## Uninstall

```bash
bash uninstall.sh
```

## Manual setup

`~/.claude/settings.json` に以下を追加:

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "/path/to/prompt-boost/scripts/prompt-boost.sh",
            "timeout": 15
          }
        ]
      }
    ]
  }
}
```

## License

MIT
