# FB ループ総括

pixi-ros2 skill を `empirical-prompt-tuning` で反復改善した結果。実行者は毎回
新規の Sonnet subagent（白紙）、検収は Opus。Markdown は [OKF](../../OKF.md) 準拠。

## 集計（全イテレーション）

| iter | シナリオ | 成功 | 精度平均 | 新規不明瞭点 | 適用修正 |
| --- | --- | --- | --- | --- | --- |
| 1 | S1, S2, S3 | 3/3 | 100% | 1（activation 挙動の誤記） | warn 文言へ訂正 |
| 2 | S1, S2, S3 | 3/3 | 100% | 1（activation TOML 共存例なし） | 結合例を追加 |
| 3 | S1, S2, S3, HS | 4/4 | 100% | 0（ノイズ級 1 件のみ） | clean-shell 例 + custom-iface 修正 |
| 4 | S1, S3, S4 | 3/3 | 100% | 0 | —（収束確認） |

- HS = hold-out（Python + PyPI/SQLModel、過適合チェック）→ 100%、過適合なし。
- S4 = custom interfaces（iter 3 で見つけた `<dependency>` バグの修正を検証）→ 成功。

## 見つけて直した skill の欠陥（empirical の収穫）

1. **activation 欠落の挙動**: 「コマンドが fail」→ 実際は「WARN が出て overlay 未
   ロード（実行は継続）」。実機で再現確認のうえ訂正。
2. **activation の 2 テーブル共存例の欠落**: `[activation] scripts` と
   `[activation.env]`（macOS の RMW）を同一 pixi.toml に併記する完全例を追加。
3. **custom interfaces の package.xml バグ**: format 3 では不正な `<dependency>`
   を使っていた → `<exec_depend>` に修正。Opus のビルドで検出、S4 で再検証。
4. **clean-shell 再現方法**（多源収束の裁量補完）: `env -i ... pixi run ...` の
   テスト例を追記。

## 結論

- 全 13 ラン（iter1-4）で **成功率 100% / 罠（rosdep・apt・pip・`source /opt/ros`・
  lockfile 手書き）への離脱 0 / hold-out 100%**。新規不明瞭点は 1→1→0→（iter4）と
  単調減少。
- 反復で見つかった欠陥はすべて修正し、後続ランで有効性を再確認した。
- 「再現性」（白紙の実行者が skill だけで再現的に正しく作業できる）は達成。
