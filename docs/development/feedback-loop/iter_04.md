# Iteration 4（最終確認）

iter 3 後のポリッシュを反映した skill v1.3 を新規 Sonnet 実行者で確認。
2 連続クリア（収束）を狙う。

## 変更点（前回差分）

- SKILL.md: 「clean shell の再現方法」として `env -i ... pixi run ...` の例を追記
  （S3 実行者が iter 1/2/3 で 3 回連続して裁量補完していた多源収束項目）。
- references/custom-interfaces.md: `package.xml` の不正タグ
  `<dependency>` → `<exec_depend>` に修正（Opus の実機ビルドで
  `InvalidPackage: must not contain the following tags: dependency` を観測し修正）。

## 実行結果（シナリオ別）

（所要時間は実行環境・並列競合で変わるため記録しない。挙動指標のみ。）

| シナリオ | 成功/失敗 | 精度 | tool_uses | retries |
| --- | --- | --- | --- | --- |
| S1 workspace 作成 | ○ | 100% (6/6) | 19 | 0 |
| S3 clean shell activation | ○ | 100% (5/5) | 13 | 2* |
| S4 custom interfaces | ○ | 100% (5/5) | 15 | 0 |

\* S3 の再試行は「pixi run の背景出力キャプチャ」が `bash -c` ラップで解決した
テスト都合（skill 無関係）。

## 不明瞭点（今回新出）

- S4: なし。修正後の custom-interfaces.md（`<exec_depend>`）で白紙の実行者が一発
  ビルド成功＝バグ修正の有効性を実証。
- S3: なし。追記した clean-shell `env -i` 例を実行者がそのまま使用（ポリッシュ有効）。
- S1: 実質なし。「ROS_DOMAIN_ID の置き場所」を挙げたが、これはテスト指示で
  domain 指定を課したことによる人工物。多源収束のため `[activation.env]` に
  ROS_DOMAIN_ID も置ける旨を 1 行追記して解消。

## 収束判定（確定）

- iter 4 は 3 シナリオすべて ○・精度 100%・実質的な新規不明瞭点 0 → **クリーン**。
- iter 3（クリーン）+ iter 4（クリーン）= **2 連続クリア → 収束**。
- 後続ランで全修正の有効性を確認済み（warn 文言 / TOML 共存例 / custom-iface
  `<exec_depend>` / clean-shell 例）。

## 収束判定

- 3 シナリオすべて ○ かつ新規不明瞭点 0 なら、iter 3 と合わせて **2 連続クリア
  ＝収束**。
