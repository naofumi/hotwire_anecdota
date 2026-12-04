---
title: ステートをReactに持たせる
subtitle: 状態をReactに寄せた場合の書き方
description: "HotwireのMPAへReactを埋め込み、商品データを初期HTMLからpropsとして渡し、useStateで価格や画像、選択状態を更新します。イベント、状態、再描画という流れをサーバ版やStimulus版と比較し、ウェブMVCとの類似点、自動再描画の利点、JSXへロジックが集まる特徴を整理します。"
layout: article
order: 30
published: true
show_siblings: true
descriptors:
  technologies:
    - React
  demo_urls:
    - ["Reactでステートを持つデモ", "/iphone"]
  related_pages:
    - /examples/store
    - /introduction/complex_ui
    - /examples/using_with_react
---

Hotwire の MPA に React を埋め込み、商品データを初期 HTML から props へ渡して `useState` で更新します。

[デモ](/react/iphone "demo")

## 考えるポイント --- points-to-consider

* 埋め込み方と初期データの渡し方は [Reactと一緒に使う](/examples/using_with_react)
* イベントハンドラ → ステート → 再レンダリング、の流れが強制される
* サーバ版・Stimulus 版と比べると、自動再描画は楽だが JSX にロジックが寄りやすい
* 背景の「複雑さ」の定義は [Reactの「複雑なUI/UX」？](/introduction/complex_ui)

## 概略 --- introduction

* ReactをHotwireのページに埋め込む必要があります。実際のApple Storeで行われている手法です。方法は[Reactと一緒に使う](/examples/using_with_react)で紹介しています
* 各オプションごとの製品価格および製品オプションの初期値をReactにあらかじめ渡す必要があります
* オプションが選択されるとイベントハンドラが`useState`のステートを更新します
* ステート変更で再レンダリングが走り、変更が反映されます

流れは イベントハンドラ → ステート → 再レンダリング です。

## コード --- code

### Reactの読み込みとデータの受け渡し --- react-load-and-data-transfer

```erb:app/views/react/iphone.html.erb
<%= provide :head, javascript_include_tag("react_iphone", "data-turbo-track": "reload", type: "module") %>
<div class="container container-lg mx-auto px-4 pt-16">
  <div class="mx-auto min-w-[1028px] lg:max-w-5xl">
    <div id="root"></div>
  </div>
</div>
<% if @catalog_data %>
  <script type="application/json" id="catalog-data">
    <% @catalog_data[:images].transform_values! { image_path(_1) } %>
    <%= @catalog_data.to_json.html_safe %>
  </script>
<% end %>
```

* `javascript_include_tag "react_iphone"`でReactで書かれたコードを読み込みます。後述しますが、Reactは`<div id="root"></div>`の箇所に挿入されます
* 製品オプションごとの価格などをReactに渡す必要があります。これは`<script type="application/json" id="catalog-data">`で行います。`@catalog_data`としてコントローラから渡されたデータを、この中にJSON形式で書き込みます
   * `image_path()`で`@catalog_data`を処理しているところは、[Railsがアセットのフィンガープリント(ダイジェスト)を追加するため](https://railsguides.jp/asset_pipeline.html#フィンガープリントと注意点)です


### Reactコードの接続とデータの読み込み --- react-code

```jsx:app/javascript/react_iphone.jsx
// ...

document.addEventListener("turbo:load", () => {
  const dataJSON = document.getElementById('catalog-data').textContent
  const data = JSON.parse(dataJSON)

  const root = createRoot(document.getElementById("root"))
  root.render(<IPhoneShow catalogData={data}/>);
});
```

* Reactを接続するために、`turbo:load`のイベントを待ちます。HotwireはSPAなので、`DOMContentLoaded`が発火するとは限りません。Turboのページ遷移の時に発火する`turbo:load`を使う方が無難です
* HTMLから`#catalog-data`要素のデータを読み込み、JSONをparseして、propsとして`IPhoneShow`コンポーネントに渡しています。これはオプションごとの価格情報などを含むデータです
* `root.render()`でReactコンポーネントの初回レンダリングをしています

### ページの表示 --- display-page

```jsx:app/javascript/react/components/IPhoneShow.jsx
import React, {useState} from "react"
import IPhone from "./models/IPhone"
import IphoneOption from "./react/components/IphoneOption"
import IphoneColorOption from "./react/components/IphoneColorOption"

export function IPhoneShow({catalogData}) {
  const [iPhoneState, setIphoneState] = useState(
    {model: null, color: null, ram: null}
  )
  const [colorText, setColorText] = useState("Color – Natural Titanium")

  const iPhone = new IPhone(iPhoneState, catalogData)

  function handleOptionChange(name, value) {
    setIphoneState({...iPhoneState, [name]: value})
  }

  function handleColorChange(color) {
    setIphoneState({...iPhoneState, color})
  }

  function handleSetColorText(selectedColor) {
    setColorText(catalogData.colors[selectedColor].full_name)
  }

  function handleResetColorText() {
    setColorText(iPhone.fullColorName())
  }

  function itemPricing(model, ram) {
    const pricing = iPhone.pricingFor(model, ram)
    return [`From \$${pricing.lump.toFixed(2)}`, `or \$${pricing.monthly.toFixed(2)}/mo.`, "for 24 mo."]
  }

  return (<>
     ...
    </>
  )
}
```

* Apple Storeページのコンポーネントです
* 選択された製品オプションを`iPhoneState`のステートに保持します
* カラー選択のところのテキストを`colorText`のステートに保持します。これはホバー時に表示するだけの内容なので、製品オプションのステートとは別に保持します
* ビジネスロジックを収めた`Iphone`クラスのインスタンスを作成します。これは**Stimulusで使用したモデルをそのまま再利用しています**
* `handleOptionChange`, `handleColorChange`の関数はオプション選択イベントを処理するイベントハンドラです。`iPhoneState`を更新します
* `handleResetColorText`はホバー時のカラーテキストを更新するものです
* コード量が多くなってしまうので、HTMLをレンダリングするJSXの箇所は省略しています。実際に[GitHub上でコードを確認する](https://github.com/naofumi/hotwire_anecdota/tree/master/app/javascript/react/components/IPhoneShow.jsx)と、[Stimulus Controllerに書いていたロジック](/examples/store/store-stimulus-state)(IPhoneオブジェクトへの移譲など)の多くがJSXの中に書き込まれていることがわかります。

## まとめ --- summary

* [Hotwireでステートをサーバに持たせた例](/examples/store/store-server-state)と構造がよく似ています
    * イベントハンドラの中で`iphoneState`ステートに保存し、IPhoneオブジェクトでロジックを処理して、コンポーネントを再レンダリングしています
      * イベントハンドラをサーバへのリクエスト送信、IPhoneオブジェクトをモデル、再レンダリングをレスポンス送信と考えると、**Reactの単方向データフロートとウェブMVCは驚くほどよく似ています**。
    * Reactはステートを更新すると自動的に再レンダリングします。そのため、Stimulusで必要だった`#render*`のメソッドが不要になります
* Stimulus Controller版では`#render*`メソッドを使ってステートをDOMに反映させました。一方でReactの場合は`IphoneShow`コンポーネント(`app/javascript/react/components/IPhoneShow.jsx`)のJSXの中にロジックが埋め込まれています(コード量が多くなるのでここでは掲載していません。[GitHub上で確認して](https://github.com/naofumi/hotwire_anecdota/tree/master/app/javascript/react/components/IPhoneShow.jsx)ください)
    * テンプレートの中にロジックを埋め込むのは[ステートをサーバに持たせた例](/examples/store/store-server-state)と同じです。[関心の分離](https://ja.wikipedia.org/wiki/関心の分離)という視点では議論がありますが、一般にHTMLとロジックの関係がわかりやすくなると思います
