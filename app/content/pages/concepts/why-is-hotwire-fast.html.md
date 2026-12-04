---
title: Turboが速い理由
subtitle: キャッシュとprefetchが速さの核
description: "Turboが高速に感じられる理由を、サーバ側HTMLレンダリング、stale-while-revalidate型キャッシュ、動的ページを含む積極的なprefetchから解説します。高速化の仕組みが古い表示を残す場合やサーバ負荷を増やす場合もあるため、各種data属性とmetaタグで制御する方法も紹介します。"
section: Performance
layout: article
order: 410
published: true
---

Turbo が速く感じられる核は、サーバ HTML・積極キャッシュ・積極 prefetch です。詳細比較は [Hotwire入門（別サイト）](https://hotwire-n-next.castle104.com/) にあり、ここはその要約です。遅延への対処は [Turboとネットワーク遅延](/concepts/turbo-network-lag) へ。

## Turboが速い理由 --- why-is-turbo-fast

* **サーバで HTML をレンダリングする** — SSR と同様、JS 未ロードでも表示でき、fetch のウォーターフォールを避けやすい
* **積極キャッシュ** — Stale-while-revalidate。先にキャッシュを見せ、裏で最新を取って差し替える
* **積極 prefetch** — 動的ページも含め先読みする。Rails 側の[キャッシュ戦略](https://guides.rubyonrails.org/caching_with_rails.html#types-of-caching)と相性がよく、リクエスト増を受け止めやすい、という読みもある

## 気をつけないといけない点 --- points-to-consider

Turboはデフォルトで高速になっていますが、キャッシュを使用しますので注意が必要です。これをオフにしなければならないこともあります。その時は下記の属性や`meta`タグなどが有用です（随時追加されますので、[公式マニュアル](https://turbo.hotwired.dev/reference/attributes)をご覧ください）。

* `data-turbo="false"`: Turbo Driveをオフにします。最終手段です。
* `data-turbo-prefetch="false"`: プレフェッチをオフにします。サーバ負担が気になるリンクにつけます。
* `data-turbo-temporary`: 特定のHTML要素がキャッシュされるのを防ぎます。
* `<meta name="turbo-cache-control">`: [特定のページのキャッシュ挙動を制御](https://turbo.hotwired.dev/handbook/building#opting-out-of-caching)します。
* `<meta name="turbo-visit-control" content="reload"> `: Turboで遷移してきた場合でもページ全体をリロードします。(Turbo Frameを使用した場合を含め)常にページ全体を描画したい場合や、React Router/Next.js/Inertia.jsの`<Link>`タグからsoft navigationしてきた際に使用します。
* `<meta name="turbo-root"> `: [Turboを特定のサブディレクトリに限定したい場合](https://turbo.hotwired.dev/handbook/drive#setting-a-root-location)に使用します。例えばReactのページは`/react/*`、Turboのページは`/turbo/*`に分けられます。なおより細かく挙動を制御したい場合は[`turbo:click`イベント](https://turbo.hotwired.dev/reference/events#turbo%3Aclick)をハンドルして、Turbo Drive的な画面遷移(soft navigation)と通常のページ遷移(hard navigation)を切り替えられます。
* `<meta name="turbo-prefetch" content="false">`: このページの[プレフェッチ](https://turbo.hotwired.dev/handbook/drive#prefetching-links-on-hover)を無効にします。重たいリンクが多いページなどで有効でしょう。

## Next.jsのキャッシュ --- nextjs-cache

Next.jsのv14でデフォルトで積極的にキャッシュを取り入れましたが、v15ではデフォルトをオフに変更しました。その後に[キャッシュの仕組みを大きく変更しました](https://nextjs.org/blog/our-journey-with-caching)。現時点では動的コンテンツをデフォルトで積極的にキャッシュしたりプレフェッチしたりするような設計にはなっていません。

