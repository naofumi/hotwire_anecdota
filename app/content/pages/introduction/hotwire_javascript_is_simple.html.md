---
title: HotwireのJavaScriptは簡単
subtitle: 高階関数やasync, await等の難解なJavaScriptは不要です。
description: "Hotwireで必要なJavaScriptが、DOM選択、イベント処理、条件分岐、配列操作といった入門書レベルで足りる理由を解説します。サーバ通信をTurboが担当するため、Reactで頻出するfetch、async、Promiseや複雑なコールバックを書く場面が少なく、初心者やデザイナーにも扱いやすいことを示します。"
layout: article
order: 40
published: true
---

Hotwire で書く JavaScript は、入門書レベルの範囲で足りることが多いです。高度な言語機能が前提にはなりません。実ファイルは [controllers](https://github.com/naofumi/hotwire_anecdota/tree/master/app/javascript/controllers) を参照してください。

## なぜ単純で足りるか --- you-can-write-hotwire-with-tutorial-level-javascript

* 高階関数を意識して書く場面は少ない（`forEach` / `filter` 程度の DOM 操作が中心）
* `async` / `await`、Promise、複雑なコールバックはほとんど出ない
  * React 側でそれらが必要になる主因は `fetch` によるサーバ通信
  * Hotwire では通信は Turbo が担い、多くは HTML 属性で足りる

入門者や、JavaScript 専業でないデザイナーにも扱いやすい、というのがここでの主張です。JS を避ける話ではなく、必要な分は書く、という話は [JavaScriptは積極的に使おう](/introduction/you-should-use-javascript) へ。

## 入門書の範囲で足りる --- javascript-introduction

[「1冊ですべて身につくJavaScript入門講座」](https://amzn.asia/d/3cE80DK) で扱う範囲は概ね次のとおりです。

* `document.querySelector()` などのセレクタ
* `element.addEventListener()` などのイベント処理
* `element.textContent` / `element.classList` などの DOM 操作
* 関数定義、`for` / `if`
* `Array` / `Object` の基本操作

本サイトの Stimulus Controller は、これに class の基本・三項演算子・`setInterval()` 程度を足せばほぼカバーできます。

![javascript-intro-book.webp](content_images/javascript-intro-book.webp "max-w-[300px] mx-auto")
