---
title: Turboとネットワーク遅延
subtitle: 遅延を想定して待ちUIを設計する
description: "Turboのサーバ通信が遅いネットワークでUIを損なう可能性と、キャッシュ、prefetch、進捗表示、aria-busyなど標準で備わる対策を解説します。意図的な遅延や低速回線で検証し、必要に応じて事前読込、待ちUI、楽観的UI、Stimulusへの切り替えを判断する方法を示します。"
layout: article
order: 320
published: true
---

Turbo はサーバと話すので、回線が遅いと体感が落ちます。キャッシュ・prefetch・進捗表示といった対策は [Turboが速い理由](/concepts/why-is-hotwire-fast) にまとめています。それでも足りないときの判断材料がこのページです。体感の比較は [いいね（遅延入りデモ）](/examples/like_button) がわかりやすいです。

## Turboはネットワーク遅延が発生しやすい --- turbo-often-creates-network-delays

組み込みの主な対策:

* 積極的なキャッシュ（Stale-while-revalidate）
* 動的ページを含む prefetch
* デフォルトの[プログレスバー](https://turbo.hotwired.dev/handbook/drive#displaying-progress)と `aria-busy` / `busy`（CSS だけで待ち表示に使える）

[システム状態の視認性](https://u-site.jp/alertbox/ten-usability-heuristics#section-1)のための工夫は多いですが、遅延そのものは消えないので確認が必要です。

## Controllerにsleepを入れて試す --- add-sleep-to-your-controller

サーバ側に寄せるとコードは単純になりやすいです。ただし体感が悪いなら本末転倒です。Controller に `sleep` を入れる、または 3G をシミュレートして、遅い状態を先に見てから対策の要否を決めます。

## 対策 --- solutions

* 本当にTurboが必要かどうかを検討します。頻繁に変更される内容でなければ、内容を先読みしておいて、Stimulusで表示・非表示を切り替えることも一つのやり方です
* [Prefetch](https://turbo.hotwired.dev/handbook/drive#prefetching-links-on-hover)を検討します（マイスホバー時にフライングしてリクエストを投げる方法）。モバイルのTouch UIの場合はhoverがありませんので、Turbo Driveのprefetchの効果が出にくくなります。この場合は[`data-turbo-preload`](https://turbo.hotwired.dev/handbook/drive#preload-links-into-the-cache)も検討できます
* Pending UI （待ちUI）と呼ばれるローダーアニメーションなどの表示を検討します
    * Turboは`<form>`や`<turbo-frames>`に`aria-busy`属性を自動的につけてくれますので、これを使えばCSSだけでローダーアニメーションが表示できる可能性があります
    * Turbo Drive, Turbo Streamsの場合は`<form>`や`<html>`タグに`aria-busy`属性が自動的につきます。また画面の最上部に横に走るローダーが自動的に表示されます
    * `<form>`送信の時は`data-turbo-submits-with`属性を使って待ちUIを実現することもできます
* Optimistic UI（楽観的UI）を検討します。楽観的UIを提供してくれるネイティブなウィジェット（例えばradioボタンやcheckboxなど）を使ったり、Stimulus controllerを作ったりすれば楽観的UIが用意できるでしょう。楽観的UIは[「いいね」ボタン](/examples/like_button)で紹介しています

## まとめ --- summary

* 通信がある以上、遅延の確認は欠かせない
* デフォルトの対策は厚いが完全ではない
* prefetch / 待ち UI / 楽観的 UI / Stimulus 先読みのどれを足すかは、体感で選ぶ
