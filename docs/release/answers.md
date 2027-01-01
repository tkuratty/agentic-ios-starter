# App Store Connect の質問への答え

答えの正しさには、ユーザーが責任を負います。書いてあるのは案で、**誰が、いつ決めたか** が入ったものだけが決定です。アプリの動きを変えたら見直します。

| 質問 | 答えの案 | 理由 | 決めた人、日付 |
|---|---|---|---|
| App のプライバシー | データを収集しない | `COLLECTS_DATA=no`。端末の外に送らない。「収集」の意味は [App privacy details](https://developer.apple.com/app-store/app-privacy-details/) | |
| 輸出（暗号） | 免除の対象でない暗号は使わない | iOS に組み込まれた機能だけを使う | |
| 主な言語 | 英語 | 訳のない国で出る言語になる | |
| カテゴリ | {主、副} | | |
| 第三者のコンテンツ | {含む、含まない} | | |
| 年齢制限 | {質問ごとの答え} | 質問の一覧は [Age ratings](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/) | |
| Made for Kids | 選ばない | 承認のあとで外せない。選ぶと、子ども向けの決まりが付く | |
| サインイン | 要らない | アカウントがない | |
| 使用許諾契約 | Apple の標準 | 独自の条件が要らない | |
| EU のトレーダー | {トレーダーか、そうでないか} | ユーザーが判断する | |
| 価格 | 無料 | [PRODUCT.md](../PRODUCT.md) | |
| 配信する国 | {国} | 中国本土は、追加の申告が要ることがある | |
| Mac、Apple Vision Pro | 配信しない | 試していない | |
| 承認のあとの公開 | 手動 | 公開の日を選べる | |
