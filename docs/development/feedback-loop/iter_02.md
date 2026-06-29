# Iteration 2

iter 1 で見つかった事実誤認（activation 欠落は「fail」ではなく「WARN」）を修正した
skill v1.1 に対し、新規 Sonnet 実行者で 3 シナリオを再評価。

## 変更点（前回差分）

- SKILL.md / golden-pixi.toml: missing `install/setup.sh` の挙動を「コマンドが
  fail する」→「`WARN Could not find activation scripts` が出て overlay 未ロード
  （実行は継続）」に訂正（Opus が実機で再現確認済み）。

## 実行結果（シナリオ別）

（所要時間は実行環境・並列競合で変わるため記録しない。挙動指標のみ。）

| シナリオ | 成功/失敗 | 精度 | tool_uses | retries |
| --- | --- | --- | --- | --- |
| S1 workspace 作成 | ○ | 100% (6/6) | 24† | 0 |
| S2 依存復旧 | ○ | 100% (5/5) | 17 | 0 |
| S3 clean shell activation | ○ | 100% (5/5) | 12 | 1* |

\* S3 の再試行はログ取得の PYTHONUNBUFFERED 未設定起因（skill 無関係）。

## 不明瞭点（今回新出）

- S1: **新規**。SKILL.md は `[activation] scripts` 単独例しか示さず、macOS で必要な
  `[activation.env] RMW_IMPLEMENTATION` との **TOML 共存書式の例が無い**。実行者は
  TOML 仕様から自力で併記したが、明示例を求めた。
- S2: なし（iter 1 の activation 誤認は修正後に再現せず＝修正が有効）。
- S3: なし。

† S1 の tool_uses=24 は references-descent でなく、topic list / pkg executables /
talker 起動など**追加検証を自発的に多く行った**ため。迷子ではない。

## 裁量補完（今回新出）

- S3: 起動確認に PYTHONUNBUFFERED と PID 指定 kill（広域 pkill 厳禁の制約に従う）。

## 所見

- iter 1 の唯一の実質指摘（S2 の activation 誤認）が修正後に解消。S2 実行者は
  failure-recovery テーブルと dependencies.md の worked example に従い一発成功。
- 罠への離脱は引き続きゼロ。

## 収束判定

- S1 結果が ○ かつ新規不明瞭点 0 なら、iter 2 は「クリア 1 回目」。iter 3
  （hold-out 含む）で 2 連続クリアを確認する。
