---
title: モーダル
subtitle: FramesとStreamsで実用的なモーダルを組む
description: "Hotwireでアクセシブルなモーダルを構築し、Turbo Framesによる内容取得、Turbo Streamsによるフォーム結果の反映、Stimulusによる表示制御を解説します。待ちUI、フォーカス、アニメーション、成功時の背景更新とトースト、失敗時のエラー表示まで、実用的なCRUDの設計を扱います。"
layout: article
order: 150
published: true
descriptors:
  component_names:
    - Modal
    - Dialog
    - Popup
  server_request: true
  state_management:
    - aria-expanded
  technologies:
    - Turbo Streams
    - Turbo Frames
    - Stimulus
  demo_urls:
    - ["デモ", "/todos"]
  related_pages:
    - /introduction/you-should-use-javascript
    - /concepts/turbo-or-stimulus
    - /concepts/turbo-network-lag
    - /concepts/stimulus-tips
    - /concepts/server-perspective-frames-vs-streams
---

表示、フォーム送信、成功／失敗の後処理までを、TurboとStimulusで組み立てます。ネイティブの`dialog`は使わず、Hotwire側の設計を追う実装です。簡易モーダルではなく、待ちUIやフォーカス、成功時の背景更新まで含めた実用寄りです。

![modal-full.mov](content_images/modal-full.mov "mx-auto max-w-full")

## 読む順番 --- reading-order

1. [表示・非表示](/examples/modal/modal-show-with-animation) — Frames で中身を取り、Stimulus で開閉・待ちUI・キーボードを扱う
2. [送信成功と後処理](/examples/modal/modal-form-success-and-hide) — Streams で背景更新・トースト・自動クローズ
3. [バリデーション失敗](/examples/modal/modal-form-failure) — 失敗時はモーダルを残し、エラー付きフォームだけ差し替える

## 考えるポイント --- considerations

* 中身の取得は Turbo Frames で足りる。送信結果の分岐（成功／失敗で更新箇所が変わる）は Turbo Streams 向き
* [アクセシビリティ要件](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/)は多いので、ESC やフォーカスなどは Stimulus で補う
* Drive / Frames はサーバを普通の MPA のままにしがち。Streams はサーバが更新手順に踏み込む。バリデーション分岐がある CRUD は後者の出番が多い
* クライアント検証で失敗を先に止められるなら、成功パスだけ考えればよく、Drive / Frames でも組みやすい

詳細は上の子ページへ。

