---
title: Reactと一緒に使う
subtitle: MPAの一部へReactを埋め込む
description: "Reactを独立SPAではなく、ERBとHotwireが描画するMPAの一部へ埋め込む利点と実装方法を解説します。初期HTMLにJSONデータを埋めてpropsへ渡すことで、追加APIやfetch、読込状態を不要にし、初期表示、SEO、エラー処理を改善しながら、必要な画面だけReactの対話性を利用できます。"
section: With Other Frameworks
layout: article
order: 140
published: true
descriptors:
  technologies:
    - React
  demo_urls:
    - ["React埋め込みデモ", "/react/iphone"]
  related_pages:
    - /examples/store
    - /examples/store/store-react-state
    - /introduction/complex_ui
---

React を独立 SPA にせず、ERB / Hotwire が描く MPA の一部へ埋め込みます。初期 HTML に JSON を載せて props へ渡せば、追加の API や fetch 待ちを減らせます。実装例は [Store の React 版](/examples/store/store-react-state) です。

## 考えるポイント --- points-to-consider

* SPA にすると初回表示・SEO・JSON API・fetch エラー処理のコストが増えやすい
* MPA 埋め込みなら、データは最初の HTML に載せられる（Apple Store も MPA 中心で一部に React）
* 必要な対話性だけ React に任せ、残りはサーバ描画のままにできる

## ReactをMPAに埋め込むメリット --- merits-embed-react-in-an-mpa

React ではしばしば SPA が選ばれますが、サーバ描画 HTML（ERB / Hotwire）へ埋め込む方が向くケースもあります。

SPA で増えやすいもの:

- 最初のページ読み込みの遅さ
- SEO の弱さ
- 動的データ用の JSON API
- fetch とエラー処理のためのステート／コード

MPA 埋め込みの利点:

- 初回表示が速くなりやすい
- SEO に強い（Apple Store は JS オフ用の簡略ページも用意）
- データが HTML に載るので追加 API が不要なことが多い
- 非同期 fetch 前提のエラー処理を減らせる

![apple-store.webp](content_images/apple-store.webp)

## Apple Store模写の例 --- apple-store

下記はApple Storeを模写した例です。Reactの埋め込み方は完全に同じにはしていませんが、同じ効果があるような方法を使用しています。

[模写の詳しい解説は別途こちら](/examples/store/store-react-state)を確認してください。

```erb:app/views/react/iphone.html.erb
<%= provide :head, javascript_include_tag("react_iphone", "data-turbo-track": "reload", type: "module") %>
<div class="container container-lg mx-auto px-4 pt-16">
  <div class="mx-auto min-w-[1028px] lg:max-w-5xl">
    <div id="root"></div>
  </div>
</div>
<% if @catalog_data %>
  <script type="application/json" id="catalog-data">
    <%= @catalog_data.tap { it[:images].transform_values! { image_path(it) } }
                     .to_json
                     .html_safe %>
  </script>
<% end %>
```

* `javascript_include_tag "react_iphone"`でReactアプリの本体の`react_iphone.jsx`を読み込んでいます
* Reactアプリは`<div id="root"></div>`に埋め込まれます。
* `<script type="application/json" id="catalog-data">`の箇所ではカタログのデータ（オプションごとの価格など）をJSON形式に変換し、記載しています
   * SPAでは`@catalog_data`をJSONとして出力するJSON APIを用意し、Reactコンポーネントから`fetch()`で読み込みます。しかしこの方法ではデータを画面に表示されるまでに無駄な遅延が発生し、UI/UXが劣化します。
   * MPAではUI/UX劣化を避けるために、最初のHTMLページにJSONデータを埋め込むことができます。
     * これはNext.jsがSSRのHydrationで使う手法とほぼ同じです。
     * Inertia.jsも同じ方法を使います。

```jsx:app/javascript/react_iphone.jsx
import React from "react";
import {createRoot} from "react-dom/client";
import {IPhoneShow} from "./react/components/IPhoneShow"

document.addEventListener("turbo:load", () => {
  const dataJSON = document.getElementById('catalog-data').textContent
  const data = JSON.parse(dataJSON)

  const root = createRoot(document.getElementById("root"))
  root.render(<IPhoneShow catalogData={data}/>);
});

```

* ページの読み込みが完了すると`turbo:load`イベントが発火し、以下の処理が行われます。なお`turbo:load`はTurboが用意しているカスタムイベントで、Turboを使用しない場合は`DOMContentLoaded`イベントを使うのが一般的です 
* 上記の`<script type="application/json" id="catalog-data">`にあったJSONのデータを読み込み、`data`オブジェクトにセットします
* `IPhoneShow`コンポーネントに`data`をprops(`catalogData`)として渡し、これを`<div id="root">`の箇所に埋め込みます

## まとめ --- summary

* HotwireをReactと一緒に使うことは簡単にできます
* `<script type="application/json" ...>...</script>`にデータを埋め込めばERBからReactにデータを渡せます。ダイナミックなコンテンツであっても、無駄なリクエストを送信せずに、優れたUI/UXを保つことができます。

![Rails 8でReactを動かしてアセットパイプラインを勉強する](https://www.youtube.com/watch?v=J2jLG7FtUu4)
