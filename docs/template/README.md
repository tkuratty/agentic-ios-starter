# {APP_NAME}

（誰の、どんな困りごとを助けるアプリかを 1文で書く。中身は [docs/PRODUCT.md](docs/PRODUCT.md) から）

いまの段階は [docs/STATUS.md](docs/STATUS.md) にあります。

## 動かす

`StarterApp.xcodeproj` を Xcode で開き、iPhone のシミュレータを選んで実行します。

実機で動かすときは、`Config/Local.xcconfig` を作り、`DEVELOPMENT_TEAM = <Team ID>` と書きます。このファイルは git に入りません。

| コマンド | 何をするか |
|---|---|
| `scripts/check.sh` | 整形、規則、文書、テスト、提出の資料、ビルド、訳の抜けをまとめて確かめる。終了コードが 0 なら合格 |
| `scripts/look.sh` | 専用のシミュレータで、最初の画面を撮る（明るい、暗い、大きな文字。言語ごと） |
| `scripts/check-release.sh` | ストアに出せる形かを、Release のアーカイブで確かめる |
| `scripts/check-store-text.sh --final` | ストアの文章とページに、長すぎる文や仮の文字がないかを確かめる |
| `scripts/rename.sh --name '新しい名前'` | 表示名を変える。`--bundle-id` と `--min-ios` も変えられる |

## 作り方

Claude に話しかけると、相談セッションになります。続きは「いまどこ？」で始められます。ルールは [AGENTS.md](AGENTS.md) にあります。

| 文書 | 中身 |
|---|---|
| [docs/PRODUCT.md](docs/PRODUCT.md) | 何を作り、何を作らないか |
| [docs/DESIGN.md](docs/DESIGN.md) | コードをどこにどう書くか |
| [docs/SECURITY.md](docs/SECURITY.md) | 何を何から守るか |
| [docs/adr/](docs/adr/README.md) | 決定とその理由 |
| [docs/release/](docs/release/README.md) | App Store に出すための資料 |
