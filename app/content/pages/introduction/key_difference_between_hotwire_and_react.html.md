---
title: HotwireとReactの違いを理解する
subtitle: アプリロジックが複雑であればあるほど、HotwireでViewをシンプルにするメリットが出てきます。
description: "HotwireとReactはどちらも高度なUIを作れる一方、データ取得、画面描画、認証認可、状態管理に必要な工数が大きく異なることを比較します。サーバでHTMLを生成するHotwireはJSON APIやOpenAPI、クライアントルーターを減らし、画面数やドメインロジックが増える大規模システムで有利だと論じます。"
layout: article
order: 30
published: true
---

React との比較で Hotwire の特徴を整理します。UI の上限は同じでも、データ取得・描画・認可に必要な周辺工数が違う、というのが骨子です。

![Rails Tokyo #4](https://www.youtube.com/watch?v=jhP4vGv3gz4)

## HotwireとReactの違い --- difference-between-hotwire-and-react

要約:

* どちらも複雑な UI は作れる。画面を JS で動かすという意味では同じで、書き方の差が主
* 画面数が多いシステムは Hotwire の方が工数・コード量を抑えやすい（ページが数百に育つ SaaS をすべて React で持つのは重い）
* ドメインロジックや認可が厚くなるほど、サーバで HTML を描く Hotwire が有利になりやすい

## UI/UXの優劣 --- differences-in-ui

実プロダクトを見るのが早いです。[37signals の Fizzy](https://www.fizzy.do/) は無料で試せ、[ソースも公開](https://github.com/basecamp/fizzy)されています。

![Fizzy demo](content_images/fizzy_demo.mov)

## 工数の差 --- differences-in-work

![json-plumbing](content_images/json-plumbing.webp)

* React 側では JSON シリアライザ、OpenAPI、クライアントルータ、fetch、認証／セッション、ステート管理などが増えやすい。Hotwire ではその多くが不要
* 負担はフロントだけでなく、バックエンドのシリアライズ／OpenAPI にも出る
* 結果として工数とコード量が減り、保守や AI 利用時のトークン消費にも効く、というのがここでの見立てです

## 複雑なデータを取り扱う --- coping-with-complex-data

* React では一画面で複数 REST を叩き、読込・エラー・ステートを抱え、仕様追加のたびに API を触ることが多い
* ERB では生きたドメインオブジェクトにテンプレートから触れる（`current_user`、`@blog.comment.author` など）。エンドポイント追加よりメソッド呼び出しで足りることが多い

画面が複雑でも、ドメインへのアクセス経路が複雑化しにくい、というのが Hotwire 側の利点です。

## 複雑なシステムの権限管理 --- managing-authorization

投稿の「削除」表示を例にします。

* React: `/me` のロールでフロントにポリシーを書く／API が `canDeletePost` を返す、など。前者は複雑化に弱い。後者はサーバ集約できるがエンドポイント設計が要る
* Hotwire: ERB で `if policy(@post).destroy?`（Pundit など）。認可ヘルパーに直接触れるので、ポリシーをフロントに写さず、API 追加も不要なことが多い

## 結論 --- conclusion

* 高度な UI 自体の上限に、特殊用途を除けば大きな差はない
* アプリとロジックが育つほど、Hotwire 側の工数・集約の利点がはっきりする



