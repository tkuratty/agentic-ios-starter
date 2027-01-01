# ADR-0001: テンプレートの構成から始める

- Status: Accepted
- Date: 2027-01-01

## Context

アイディアを持つ人が 1人で、AI と一緒に iPhone アプリを作り、App Store に出す。お金と手間をかけず、AI の間違いを人が全部読まなくても見つけられる形が要る。

## Decision

- Xcode のプロジェクトと SwiftUI で作る。判断は `AppCore` に分け、端末なしでテストする。
- はじめは、通信、データの収集、アカウント、外のパッケージなし。iPhone だけ、iOS 26.0 以降、日本語と英語。変えるのはアイディアごとの選択で、そのときに ADR を書く。
- 相談セッションがユーザーと話し、子セッションが別の worktree で作業する。書いていない検証役が、取り込むコミットそのものを確かめる。
- 作業ごとの手順はスキルに分け、要るときだけ読む。いつも読む `AGENTS.md` は短く保つ。
- 検査は Mac の `scripts/check.sh` で行い、CI は週に 1回と、CI 自身かパッケージの定義を変える PR だけにする。

## Options considered

| Option | Result | Reason |
|---|---|---|
| Xcode のプロジェクト | Chosen | Apple の新しい機能をすぐ使え、間に入る道具がない |
| Expo / React Native | Rejected | Android も出すなら有利。iPhone だけなら、間の層と更新の手間が増える |
| Xcode のプロジェクトを道具で生成する（XcodeGen、Tuist） | Rejected | 道具を入れる手間が増える。フォルダの同期と xcconfig で、プロジェクトファイルをほとんど直さずに済む |
| 1つのセッションで全部する | Rejected | 話が長くなると前の決定を忘れやすく、書いた本人が自分の間違いを確かめることになる |
| すべての手順を `AGENTS.md` に書く | Rejected | 毎回全部を読むことになり、守られにくくなる |
| すべての PR で macOS の CI を動かす | Rejected | macOS の分数は高く、非公開のリポジトリの無料枠をすぐ使い切る |

## Consequences

- Mac が要る。Android には出せない。
- Mac での検査の結果は、報告を信じることになる。検証役が同じ検査をやり直すことで補う。
- iPad、広告、アカウント、課金を足すときは、手順とチェックリストも足す。
