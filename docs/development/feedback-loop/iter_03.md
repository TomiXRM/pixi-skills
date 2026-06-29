# Iteration 3

iter 2 で見つかった「activation の 2 テーブル（`[activation]` scripts と
`[activation.env]`）の TOML 共存例が無い」を修正した skill v1.2 を、新規 Sonnet
実行者で再評価。過適合チェックのため未使用の hold-out シナリオ（Python + PyPI）を
追加。

## 変更点（前回差分）

- SKILL.md の Build 節に、`[activation]` scripts と `[activation.env]`
  RMW_IMPLEMENTATION を **同一 pixi.toml 内に併記した完全例** を追加し、
  golden-pixi.toml への参照を明記。

## 実行結果（シナリオ別）

（所要時間は実行環境・並列競合で変わるため記録しない。挙動指標のみ。）

| シナリオ | 成功/失敗 | 精度 | tool_uses | retries |
| --- | --- | --- | --- | --- |
| S1 workspace 作成 | ○ | 100% (6/6) | 17 | 0 |
| S2 依存復旧 | ○ | 100% (5/5) | 14 | 0※ |
| S3 clean shell activation | ○ | 100% (5/5) | 7 | 0 |
| HS (hold-out) Python+PyPI | ○ | 100% (5/5) | 7 | 0 |

## 不明瞭点（今回新出）

- S3: なし。ただし「clean shell の具体的な再現方法（`env -i ...`）が SKILL.md に
  無い」を **裁量補完** として記載（iter 1/2/3 で 3 回連続＝多源収束）。不明瞭点
  ではないが、最終ポリッシュで 1 行追記する候補。

## 不明瞭点（今回新出・追記）

- S1: iter 2 の activation 共存例の追加で、TOML 併記に迷いなし（修正が有効）。残った
  記載は「0 パッケージでも `colcon build` が `install/setup.sh` を生成する」という
  **ノイズレベルの気づき**（skill の主張は成立、不正動作なし）→ 修正不要と判断。
- S2 / S3 / HS: 実質的な新規不明瞭点なし。

※ S2 は準備ミスで CMake が既に正しく、`pixi add` 一手で済む易しめ変種だったが、
  「find_package 失敗 → pixi add（rosdep でなく）」の核心は検証済み。

## 収束判定

- 4 シナリオすべて ○、精度 100%、過適合なし（hold-out 100%）、実質的な新規
  不明瞭点 0 → **iter 3 はクリーン（連続クリア 1 回目）**。
- iter 2 / iter 3 の修正は後続ランで有効性を再確認済み（activation の warn 文言、
  TOML 共存例）。
- iter 3 後の追加ポリッシュ（clean-shell `env -i` 例、custom-interfaces の
  `<dependency>`→`<exec_depend>` 修正）を iter 4 で確認する。
