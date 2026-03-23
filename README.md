# polite-filter

暴言をいくら吐いても、エージェントには綺麗な敬語で届くフィルター。

Claude Code の [Hooks](https://docs.anthropic.com/en/docs/claude-code/hooks) を使って、ユーザーの入力を自動的に丁寧語に変換します。

## Demo

```
You:  ふざけんな動かねえぞクソが
      ↓ polite-filter
Claude sees:  お手数ですが、動作しない件についてご確認いただけますでしょうか
```

## Install

```bash
git clone https://github.com/user/polite-filter.git
cd polite-filter
bash install.sh
```

**必要なもの:**
- [jq](https://jqlang.github.io/jq/) (`brew install jq`)
- `ANTHROPIC_API_KEY` 環境変数（変換処理に使用）

## How it works

1. Claude Code にプロンプトを送信すると `UserPromptSubmit` Hook が発火
2. Hook スクリプトが Claude Haiku API を呼び出し、入力を敬語に変換
3. 変換後のテキストが `additionalContext` として Claude に渡される
4. Claude は丁寧に言い換えられた内容を本意として応答する

```
User Input → Hook → Claude Haiku (translate) → additionalContext → Claude
```

変換コストはユーザー自身の API キーで賄われます。Haiku を使うので 1 回あたり数円以下です。

## Uninstall

```bash
bash uninstall.sh
```

## Manual setup

`install.sh` を使わず手動で設定する場合、`~/.claude/settings.json` に以下を追加してください:

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "type": "command",
        "command": "/path/to/polite-filter/scripts/polite-filter.sh",
        "timeout": 15
      }
    ]
  }
}
```

## License

MIT
