# App Store に出すための資料

| 資料 | 中身 | 使うスキル |
|---|---|---|
| [checklist.md](checklist.md) | 要件、確かめ方、Apple のページ | `submit-for-review` |
| [answers.md](answers.md) | App Store Connect の質問への答えと理由 | `enter-app-store-connect` |
| [claims.md](claims.md) | ストアとページに書いたことの根拠 | `write-store-material` |
| [device-test-plan.md](device-test-plan.md) | 実機のテスト計画と結果 | `test-on-device` |
| [store/](store/) | ストアの文章。1ファイルが 1つの欄 | `write-store-material` |
| [site/](site/) | 公開するプライバシーポリシーとサポートのページ | `publish-pages` |
| [icon/](icon/) | アイコンの元の絵 | `write-store-material` |

`{ }` は、まだ埋めていないところです。`scripts/check-store-text.sh --final` が、`store/` と `site/` に残っていないかを見ます。

`store/<言語>/whats_new.txt`（新機能）は、2つ目の版から要ります。最初の版にはありません。
