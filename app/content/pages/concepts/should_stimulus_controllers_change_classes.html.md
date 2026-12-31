---
title: Stimulus ControllerはCSS classを変更するべきか？
subtitle: 表示と振る舞いの責務を分ける
description: "Stimulus ControllerからCSSクラスを直接変更すべきかを、表示と振る舞いの責務分離という観点で検討します。Stimulus Values、aria属性、CSSクラスそれぞれの特徴を比較し、複雑さやアクセシビリティ、Tailwind CSSの利用状況に応じて状態を保持し表示へ反映する基準を示します。"
layout: article
order: 130
published: true
---

Controller に振る舞いだけを持たせ、表示は HTML / CSS に寄せる、という分け方があります。そのとき CSS クラスを Controller にハードコードするのは避けたい、というのが出発点です。

実例のトーンは [トグル](/examples/toggle)（`aria-checked` + CSS）や [アコーディオン](/examples/accordion) が近いです。

## 考え方 --- approach

* 振る舞い（いつ開くか、いつ送るか）は Stimulus
* 見た目（色・表示／非表示・アニメ）は HTML / CSS
* クラス名を Controller に書くと、表示の変更のたびに JS を触ることになる

## 表示制御に使えるもの --- how-should-stimulus-controllers-control-html-elements

* `data-*-value` — Stimulus [Values](https://stimulus.hotwired.dev/reference/values)。`*ValueChanged` が自動で呼ばれる
* `aria-*` — アクセシビリティで必要なときは結局制御する。名前と使い方が規約で決まっている
* CSS class — すぐ見た目に効くが、振る舞いと表示が混ざりやすい

## 選ぶ基準 --- my-guidelines

* 操作が複数、または影響範囲が広い → Values。表示反映は CSS 擬似セレクタか、`*ValueChanged` で aria を更新してから CSS
* 単純で適切な aria がある → アクションから直接 aria を書き換え、CSS で読む
* 単純で aria が無いとき
  * Values + CSS 擬似セレクタ
  * またはクラス直接変更（Tailwind だとクラスが多くなりがちなので Values の方が楽なことが多い）
* クラスを直接変えるなら [CSS classes](https://stimulus.hotwired.dev/reference/css-classes) で名前を HTML 側に寄せると、責務の混在を抑えやすい

関連: [Stimulusのコツ](/concepts/stimulus-tips)、[HTML生成を避ける理由](/concepts/why-avoid-rendering-html-in-stimulus)
