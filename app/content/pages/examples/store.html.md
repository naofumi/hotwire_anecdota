---
title: Apple Store模写（複雑なステート）
subtitle: 複雑な選択状態をどこに持つか比較する
description: "Apple Store風の商品選択画面を題材に、価格、画像、選択可否が連動する複雑な状態をサーバ、Stimulus、Reactの三方式で管理して比較します。実装場所よりもモデルへビジネスロジックを集約することが重要であり、Stimulusでも複雑な状態を扱え、サーバ管理が最も単純になる場合を示します。"
layout: article
order: 120
published: true
descriptors:
  technologies:
    - Turbo Streams
    - Stimulus
    - React
  related_pages:
    - /introduction/complex_ui
    - /concepts/stimulus-typical-structure
    - /concepts/turbo-or-stimulus
    - /examples/using_with_react
  demo_urls:
    - ["サーバでステートを持つデモ", "/iphone"]
    - ["Stimulusを使用してクライアントでステートを持つデモ", "/components/iphone"]
    - ["Reactを使用してクライアントでステートを持つデモ", "/react/iphone"]
---

価格・画像・選択可否が連動する商品選択画面を、サーバ / Stimulus / React の三通りで持ち方を比べます。実装場所より、ビジネスロジックをモデルへ寄せられるかが効きます。

![iphone.mov](content_images/iphone.mov "mx-auto max-w-full")

## 読む順番 --- reading-order

1. [サーバに持たせる](/examples/store/store-server-state) — 選択のたびに通信し、Morphing で差し替える。いちばん単純になりやすい
2. [Stimulus に持たせる](/examples/store/store-stimulus-state) — 通信なし。Values → Targets の単方向で複数箇所を更新
3. [React に持たせる](/examples/store/store-react-state) — MPA に埋め込んだ React。実際の Store に近い形 → [Reactと一緒に使う](/examples/using_with_react)

## 考えるポイント --- points-to-consider

* 複数の操作が一つの選択状態を変え、価格・画像・選択可否など複数箇所へ同時に効く
* 置き場所（サーバ / Stimulus / React）より、計算と遷移をモデルへ寄せられるかが効く
* サーバ持ちは通信がある代わりにロジックが単純になりやすい。クライアント持ちは通信なしだが、初期データの渡し方と描画の手間が増える

## Apple Storeの模写 --- complex-state

模写で起きていることは次のとおりです。

* オプション選択に応じて合計価格と、各オプション横の「こう変えたら合計いくら」が更新される
* カラー選択で画像が切り替わる
* 前の選択肢が決まるまで次は選べない（[状態遷移](https://ja.wikipedia.org/wiki/状態遷移図)に近い管理）

Stimulus 版と React 版はネットワーク通信しません。価格更新も含めブラウザだけで処理します。

複雑になりやすい理由は、複数の操作がステートを変え、その結果が価格・画像・選択可否など複数箇所へ同時に効くからです。背景は [Reactの「複雑なUI/UX」？](/introduction/complex_ui) も参照してください。

## 実装してみた結果 --- results

詳細は子ページへ。全体の印象だけ先に書きます。

* 比較的複雑なステートでも Hotwire で足りる。サーバ持ちがいちばん簡単で、Stimulus Values だけでも整理できる
* 書きやすさの差は React vs Hotwire より、ERB/JSX のように HTML とロジックを寄せられるかどうか
* どの手法でも `IPhone.js` / `Iphone.rb` のような view model にロジックを収めると差は小さくなる

## 複雑さはモデルで管理すること --- manage-complexity-in-the-model

ステートの置き場所（サーバ / Stimulus / React）より、モデル側で計算と遷移をはっきりさせることの方が効きます。Stimulus と React の差は、主にモデルの値を view へ映す手間に出ます。サーバ持ちならその都度計算するだけで、カタログ一式を先にブラウザへ載せる必要も減ります。

