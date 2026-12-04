---
title: HotwireはMPAから作る
subtitle: まずMPAで成立させ、段階的に磨く
description: "Hotwireで最初から完成形のインタラクティブUIを目指さず、まず単純なMPAとして機能を成立させ、必要に応じて段階的に改善する開発手順を紹介します。いいねボタンをTurbo Drive、Turbo Streams、楽観的UIへ発展させる例を通じて、複雑さを少しずつ追加する考え方を示します。"
section: Tips
layout: article
order: 20
published: true
---

最初から完成形のインタラクティブ UI を目指さない方がうまくいきやすいです。まずは単純な MPA として機能を成立させ、必要になったところだけ磨きます。

デザインが固まっていないときだけでなく、固まっているときでも、段階的に近づけた方が追いやすいことが多いです。

## なぜ段階的にするか --- why

* 最初から Streams や楽観的 UI を入れると、要件の核（データが正しく更新されるか）が見えにくくなる
* Drive で動く形があると、後から「どこだけ部分更新するか」「どこだけ即時反応が必要か」を切り出しやすい
* サーバ側のモデルとルーティングを先に固めておける

関連: [POST/Redirect/GET](/concepts/post-redirect-get)、[Turboとネットワーク遅延](/concepts/turbo-network-lag)

## 具体例：いいねボタン --- example

[Optimistic UI（いいね）](/examples/like_button) がこの進め方そのものです。

1. [Turbo Drive 版](/examples/like_button/like-turbo-drive) — MPA として機能を成立させる
2. [Turbo Streams 版](/examples/like_button/like-turbo-stream) — 該当箇所だけ差し替える
3. [楽観的 UI 版](/examples/like_button/like-optimistic) — 応答前に見た目を変える

モーダルのシリーズ（[表示](/examples/modal/modal-show-with-animation) → [成功](/examples/modal/modal-form-success-and-hide) → [失敗](/examples/modal/modal-form-failure)）も、同じ「分割して足す」感覚です。

## 実務での進め方 --- practice

1. Drive / Frames で CRUD を通す（定石の PRG を含む）
2. スクロールや待ち時間が気になる箇所だけ Streams / Morphing / 待ち UI を足す
3. まだ遅いと感じる操作だけ楽観的 UI や Stimulus 側の先読みを検討する

全部を最初から最適にする必要はありません。動く形を先に置き、体感で効くところから足します。
