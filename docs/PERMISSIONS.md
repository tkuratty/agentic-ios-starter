# 許可の案

Claude Code の許可の設定は、ユーザーだけが変えます。AI は `.claude/settings.json` を作りも直しもしません。

確認の回数を減らしたいときは、次を `.claude/settings.json`（みんなで共有）か `.claude/settings.local.json`（この Mac だけ）に自分で書きます。許可の行は、このフォルダを信頼すると答えたあとに効きます。書き方は [Claude Code の文書](https://code.claude.com/docs/en/permissions)にあります。

```json
{
  "permissions": {
    "allow": [
      "Bash(scripts/check.sh *)",
      "Bash(scripts/check-release.sh *)",
      "Bash(scripts/check-store-text.sh *)",
      "Bash(scripts/look.sh *)",
      "Bash(swift test *)",
      "Bash(swift format *)",
      "Bash(git status *)",
      "Bash(git diff *)",
      "Bash(git log *)"
    ],
    "deny": [
      "Bash(xcrun altool *)",
      "Bash(xcrun notarytool *)",
      "Bash(gh repo edit *)",
      "Bash(gh repo delete *)",
      "Bash(git push --force *)"
    ]
  }
}
```

`scripts/` を許すと、その中身を変えたあとの動きも許すことになります。`git push` と `gh pr merge` は、案に入れていません。毎回確かめるためです。
