---
title: Stimulusのコア・コンセプト
subtitle: Controller・Action・Targetの三点
description: "Stimulusの核となるController、Action、Targetの役割と、イベントから画面更新までの流れを整理します。通常はHTMLを生成せず、サーバが描画したDOMへ動作を加えること、状態はValuesやHTMLなど適切な場所に保持でき、他のJavaScriptライブラリとも共存できることを解説します。"
layout: article
order: 120
published: true
---

Stimulus の核は Controller・Action・Target の三点です。サーバが描いた HTML に振る舞いを足し、通常は HTML を生成しません。出典の骨格は [The Origin of Stimulus](https://stimulus.hotwired.dev/handbook/origin) にあり、ここはその整理です。

デモで触るなら [トグル（Stimulus）](/components/toggle_stimulus "demo") や [アコーディオン](/examples/accordion) が小さい入口です。

## 三点 --- 3-core-concepts

* **Controller** — Action を受け、処理し、結果を Target へ出す。全体のまとめ役
* **Action** — ブラウザのイベントを受け、Controller のメソッドを呼ぶ
* **Target** — Controller から参照する DOM。結果の出力先であり、状態の読み取り元にもなる

流れのイメージは「イベント → Action → Controller → Target」です。複雑なときは Values を挟む単方向にすると追いやすい → [Stimulus Controllerの構造](/concepts/stimulus-typical-structure)

## （通常は）HTMLを生成しない --- do-not-generate-javascript

* Stimulus はサーバ生成の既存 HTML に繋がり、クラス・並び・テキストなどを変える
* 新しい DOM を作ることもできるが少数派。許容されるケースは [HTML生成を避ける理由](/concepts/why-avoid-rendering-html-in-stimulus#when-html-is-allowed)

## ステートの管理 --- managing-state

ステートは HTML 要素に持たせることが多いですが、必須ではありません。[Values](https://stimulus.hotwired.dev/reference/values) もあるので、「どこに持ってもよい。ケースで選ぶ」が実務的です。選び方の指針は [Stimulusのコツ](/concepts/stimulus-tips) と [CSS classを変更するべきか](/concepts/should_stimulus_controllers_change_classes) へ。

## 他ライブラリと一緒に使う --- use-with-other-libraries

Stimulus は他の JS と共存できます（例: Rails の Trix は Stimulus 製ではない）。Chart.js 埋め込みは [Chart.js例](/examples/chartjs)、React 埋め込みは [Reactと一緒に使う](/examples/using_with_react) を参照してください。
