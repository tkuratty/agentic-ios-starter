# App Store 公開のチェックリスト

Apple の要件は変わります。**提出のたびに、リンク先を読み直してください。** 要件は、とくに書いたもののほかは 2027-01-01 に Apple のページで読みました。

状態は 未、済、対象外、残る のどれかです。済には証拠を書きます。

## 読み直した記録

| 日付 | 版 | 読んだページ | 変わっていたこと |
|---|---|---|---|

## 一度決めると変えられないもの

| もの | いつから | どこで止まるか |
|---|---|---|
| バンドル ID（ストアに出すと公開される。GitHub のアカウント名が入っていれば、結びつく） | 最初のビルドを上げたあと | `scripts/check-release.sh`、`build-release` の手順 2 |
| 必要な機種の条件（[UIRequiredDeviceCapabilities](https://developer.apple.com/documentation/bundleresources/information-property-list/uirequireddevicecapabilities)。2026-12-28 に読んだ） | 最初の版のあと。ゆるめることだけできる | `build-release` の手順 2 |
| SKU | アプリを登録したあと | `enter-app-store-connect` |
| Made for Kids | 承認のあと | `enter-app-store-connect` |
| 公開ページの URL | 出した版の中に残る | `publish-pages` の手順 5 |

## アプリとビルド

| 要件 | 確かめ方 | 状態と証拠 |
|---|---|---|
| iOS 26 の SDK 以降。2027年4月から iOS 27 の SDK 以降で、対象は iOS 15 以降（日は書かれていない）。[Submitting](https://developer.apple.com/app-store/submitting/)、[Upcoming requirements](https://developer.apple.com/support/upcoming-requirements/) | `scripts/check-release.sh` | 未 |
| 完成している。仮の文字や壊れたリンクがない。[2.1(a)](https://developer.apple.com/app-store/review/guidelines/#app-completeness) | `scripts/check-release.sh`、実機テスト | 未 |
| アイコン。透明な部分がない | `scripts/check-release.sh`、`scripts/render-icon.swift` | 未 |
| 輸出の申告。[ITSAppUsesNonExemptEncryption](https://developer.apple.com/documentation/bundleresources/information-property-list/itsappusesnonexemptencryption) が `NO` で正しいか | `scripts/check-release.sh`、[answers.md](answers.md) | 未 |
| 理由の要る API の申告。[Required reason API](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api) | `scripts/rules.sh` | 未 |
| 版の番号が App Store Connect と同じ。ビルド番号が前より大きい | `scripts/check-release.sh` の最後の行 | 未 |
| 「TestFlight Internal Only」で上げていない。このビルドはストアに出せない | Organizer の記録 | 未 |
| 実機で動く | [device-test-plan.md](device-test-plan.md) | 未 |

## プライバシーと連絡先

| 要件 | 確かめ方 | 状態と証拠 |
|---|---|---|
| プライバシーポリシーへのリンクが、アプリの中とストアの両方にある。[5.1.1(i)](https://developer.apple.com/app-store/review/guidelines/#data-collection-and-storage) | 実機で開く | 未 |
| アプリの中とサポートのページに、連絡する方法がある。[1.5](https://developer.apple.com/app-store/review/guidelines/#developer-information) | 実機で開く | 未 |
| プライバシーの答えを入れ、**「公開」も押した**。[Manage app privacy](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy/) | 読み込み直して見る | 未 |
| 許可の理由が、すべての言語にある。断っても使える（5.1.1） | `scripts/check-release.sh`、実機テスト | 未 |
| アカウントを作れるなら、アプリの中で消せる（5.1.1(v)） | 実機テスト | 未 |
| 個人のデータをほかの会社（AI のサービスを含む）に渡すなら、先に知らせて許可を得る。[5.1.2(i)](https://developer.apple.com/app-store/review/guidelines/#data-use-and-sharing) | レビュー | 未 |

## ストアのページ

| 要件 | 確かめ方 | 状態と証拠 |
|---|---|---|
| 名前と副題は 30 文字、宣伝文 170 文字、説明 4000 文字、キーワード 100 **バイト**、審査メモ 4000 バイト。[Platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) | `scripts/check-store-text.sh --final` | 未 |
| 書いたことが本当。[2.3](https://developer.apple.com/app-store/review/guidelines/#accurate-metadata) | [claims.md](claims.md) | 未 |
| 画像が、言語ごとに要る大きさである。中型（1179 × 2556 か 1206 × 2622）は必須。iPhone Duo は、2027年4月から iOS 27.1 以降の SDK で必須になると書かれている。iPad で動くなら iPad も。[Screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) | `sips` と目 | 未 |
| 新機能（2つ目の版から） | `scripts/check-store-text.sh` | 未 |
| 年齢制限の質問に答えた。[Age rating](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/) | [answers.md](answers.md) | 未 |
| 著作権、審査の連絡先、審査メモ、サインインの要否 | 画面で見る | 未 |

## 契約と国

| 要件 | 確かめ方 | 状態と証拠 |
|---|---|---|
| Apple Developer Program。個人なら本名が販売元として出る。[Enroll](https://developer.apple.com/programs/enroll/) | ユーザー | 未 |
| EU のトレーダーの申告。EU で配信しなくても要る。トレーダーなら住所、電話、メールが EU のストアに出る。[DSA](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/) | ユーザー | 未 |
| 中国本土に出すなら、AI が作る内容の申告と、当てはまれば届け出番号。[China mainland](https://developer.apple.com/help/app-store-connect/manage-compliance-information/view-china-mainland-compliance-information/) | 出さないなら対象外 | 未 |
| 韓国に拠点があるなら、追加の情報。[Korea](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-korea-compliance-information/) | ユーザー | 未 |
| 有料か課金なら、有料アプリの契約、銀行、税。[Agreements](https://developer.apple.com/help/app-store-connect/manage-agreements/sign-and-update-agreements/)（読んでいない） | 無料なら対象外 | 未 |
| Mac と Apple Vision Pro への配信。試していないなら外す | 画面で見る | 未 |

各国の法律は調べていません。気になる国があれば、専門家に聞いてください。

## 更新のとき

| 要件 | 状態と証拠 |
|---|---|
| 前の版から上げても、データが残る（ストアの版を入れてから、新しい版を入れる） | 未 |
| 段階的に配るか。7日で 1、2、5、10、20、50、100%。合わせて 30日まで止められる。[Phased release](https://developer.apple.com/help/app-store-connect/update-your-app/release-a-version-update-in-phases/) | 未 |
