---
title: Optimistic UI (楽観的UI)
subtitle: Driveから楽観的UIへ段階的に磨く
description: "いいねボタンを題材に、最小構成のTurbo Driveから部分更新するTurbo Streams、即時反応する楽観的UIへ段階的に改善します。通信回数、スクロールなどのDOM状態、待ち時間、コード量の違いを比較し、最初は単純に作り、必要なUXだけを後から最適化するHotwireの進め方を示します。"
layout: article
order: 110
published: true
descriptors:
  server_request: true
  state_management:
    - Stimulus Values
  technologies:
    - Stimulus
  related_pages:
    - /concepts/how-to-start
    - /concepts/turbo-network-lag
    - /concepts/post-redirect-get
    - /concepts/server-perspective-frames-vs-streams
  demo_urls:
    - ["Turbo Driveによるデモ", "/todos?variant=drive"]
    - ["Turbo Streamsによるデモ", "/todos?variant=streams"]
    - ["楽観的UIによるデモ", "/todos?variant=optimistic"]
---

「いいね」ボタンを題材に、まず動くMPAを作り、必要になったところだけ部分更新や即時反応へ進めます。最終形は楽観的UIですが、最初からそこに到達する必要はありません。

デモではモバイル回線を想定して、サーバ応答に0.3秒の遅延を入れています。

![likes.mov](content_images/likes.mov "max-w-[500px] mx-auto")

## 読む順番 --- reading-order

1. [Turbo Drive版](/examples/like_button/like-turbo-drive) — 画面全体を再描画する最小構成。POST/Redirect/GETとMorphingでスクロールを保つ。
2. [Turbo Streams版](/examples/like_button/like-turbo-stream) — 該当ボタンだけを差し替え、通信を一往復に減らす。
3. [楽観的UI版](/examples/like_button/like-optimistic) — 応答前に見た目を変え、待ち時間を感じにくくする。

この進め方そのものは[HotwireはMPAから作る](/concepts/how-to-start)と同じです。

## 考えるポイント --- points-to-consider

* 「いいね」はサーバと同期する必要があるので Turbo を使います。やり方は次の三つです。
  * **Turbo Drive:** 押すたびに画面全体をサーバで再描画する
  * **Turbo Streams:** 該当行（ボタン）だけを再描画する
  * **楽観的UI:** 押した直後にブラウザ側で表示を変え、裏で Drive か Streams で同期する
* ネットワーク待ちは UX を落とします。応答前の更新は Stimulus で足します → [Turboとネットワーク遅延](/concepts/turbo-network-lag)

## 実装 --- actual-implementation

詳細なコードは上の子ページにあります。まずは Drive から開き、差分だけ追うと追いやすいです。
