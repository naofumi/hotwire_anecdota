---
title: TypeScript vs. ERBの型安全性
subtitle: 静的型を頑張って記述しても、それだけでは型安全性は高くなりません。
description: "TypeScriptが内部の型しか保証せず、実行時やJSON APIとの不整合を防げない点をReactとERBから比較します。RubyとERBは存在しない属性へのアクセスを実行時エラーにし、Controller testやRequest specで検出できるため、追加の契約検証なしでも本番バグを防ぎやすいと論じます。"
layout: article
order: 90
published: true
---

TypeScript を足しても、それだけでは本番の型安全は保証されません。Ruby / ERB は実行時の強い型付けのおかげで、追加の契約検証なしでも壊れに気づきやすい、というのがここでの主張です。

![TypeScript vs. ERBの型安全性](https://www.youtube.com/watch?v=pUmNdI2PIj0 "mx-auto max-w-full")

* Ruby / ERB は実行時に[強い型付け](https://ja.wikipedia.org/wiki/%E5%9E%8B%E3%82%B7%E3%82%B9%E3%83%86%E3%83%A0#%E5%BC%B7%E3%81%84%E5%9E%8B%E4%BB%98%E3%81%91%E3%81%A8%E5%BC%B1%E3%81%84%E5%9E%8B%E4%BB%98%E3%81%91)なので、存在しないフィールドへのアクセスはエラーになる。controller / request の簡単なテストでも拾いやすい（例: DB カラム名変更の取りこぼし）
* React / JSX は実行時に[弱い型付け](https://ja.wikipedia.org/wiki/%E5%9E%8B%E3%82%B7%E3%82%B9%E3%83%86%E3%83%A0#%E5%BC%B7%E3%81%84%E5%9E%8B%E4%BB%98%E3%81%91%E3%81%A8%E5%BC%B1%E3%81%84%E5%9E%8B%E4%BB%98%E3%81%91)で、存在しないプロパティでも落ちにくい
  * JSX が `undefined` を空白に寄せる設計の影響が大きい[^undefined]
  * QA や通常の E2E でもすり抜け、本番に出やすい
  * TypeScript は実行時にはいない。「定義した型が正しければこうなる」までで、前提の型の正しさ自体は保証しない（例: JSON API のプロパティ名変更）

[^undefined]: JavaScript は `undefined` を `"undefined"` 文字列にすることもある。空白よりは目立つが、根本解決ではない。

## 結論 --- conclusion

* 追加ツールと細かい契約検証なしでは、本番バグを減らす意味での型安全は Ruby / ERB の方が得やすい
* 画面に出すデータを正確に保ちたいなら、その観点では ERB 側が有利、というのがこのページの結論です
