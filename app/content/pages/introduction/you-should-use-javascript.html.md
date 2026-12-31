---
title: JavaScriptは積極的に使おう！
subtitle: 優れたUI/UXにはJavaScriptが欠かせません。Hotwireも例外ではありません。
description: "HotwireはJavaScriptを書かない技術ではなく、不必要なコードを送らず、必要な動作には積極的にStimulusを使う思想だと解説します。実際のHotwire製品のController数も示し、コード量の削減より良いUIを優先しつつ、Reactより簡単なJavaScriptで実現する姿勢を提案します。"
layout: article
order: 50
published: true
---

Hotwire は「JavaScript を書かない技術」ではありません。送る量は抑えつつ、必要な動きには Stimulus を積極的に使う、という立場です。

## HotwireでJavaScriptを使わないのは誤解 --- the-myth-of-not-using-javascript

入門書は Stimulus に紙幅を割かず、「JS なしでも UI が作れる」面を前面に出すことがあります。それは入口としてはわかりやすい一方、本番の使い方の全部ではありません。

意図は *without using much JavaScript*（あまり多くの JavaScript を使わない）です。メガバイト級のカスタム JS を送ることには否定的でも、必要なカスタム JS を書くのは Hotwire 流です。

37signals の [Hey](https://www.hey.com) では百数十個の Stimulus Controller が使われている、という話もあります。不必要な JS を書かないことと、必要な UI のために書くことは両立します。

![Hey Controllers](content_images/hey-controllers.webp "mx-auto w-[500px]")

## 大切なことは良いUI/UXを作ること --- the-important-thing-is-ui

Hotwire は [37signals のプロダクト](/introduction/key_difference_between_hotwire_and_react#differences-in-ui)や [Cookpad](https://techlife.cookpad.com/entry/2024/11/13/130000) のような、UI を妥協しにくい場でも使われています。

優先順位は「JS の量を減らすこと」より「良い UI/UX」です。Stimulus の型に慣れることが近道になります。書く JS 自体は React より単純で、非同期や高階関数はあまり出ません → [HotwireのJavaScriptは簡単](/introduction/hotwire_javascript_is_simple)。
