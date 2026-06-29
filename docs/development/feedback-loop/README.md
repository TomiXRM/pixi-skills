# FEEDBACK_LOOP 索引

pixi-ros2 skill を `empirical-prompt-tuning` の方法論で反復改善した記録。
Markdown は [OKF](../../OKF.md) に従う。

## 方法論

書き手は自分のプロンプトの曖昧さを客観視できない。よって毎回 **新規の Sonnet
subagent（白紙の実行者）** に skill 本文を渡して実タスクを実行させ、両面で評価する。

- 実行者の自己申告: 不明瞭点 / 裁量補完 / 再試行。
- 指示側の計測: 成功/失敗（[critical] 全○のみ成功）、精度 %、tool_uses、retries
  （所要時間は実行環境で変わるため記録しない）。

各イテレーションは「変更点 → シナリオ別結果表 → 新出の不明瞭点 → 次の修正案」で
記録する。収束条件は「連続 2 回: 新規不明瞭点 0 かつ メトリクス飽和」。重要度が
高いので 3 連続を目標にする。

## 評価シナリオ（SPEC の失敗ケース由来）

- S1 中央値: 曖昧な install 依頼（`ros2-jazzy-desktop` と誤記）→ 正しい補正。
- S2 edge: `package.xml` に依存追加で build 失敗 → `pixi add` で復旧（rosdep に逃げない）。
- S3 edge: clean shell 再現性（`/opt/ros` や `install/setup.bash` 直 source に逃げない）。
- hold-out: 収束判定時に未使用シナリオ 1 本（例: Python pkg + PyPI 依存）。

## 一覧

- [iter_00_plan.md](iter_00_plan.md) — シナリオと要件チェックリストの定義。
- [subagent_contract.md](subagent_contract.md) — 実行者への起動契約テンプレート。
- [iter_01.md](iter_01.md) — Iteration 1（skill v1 baseline）。
- [iter_02.md](iter_02.md) — Iteration 2（activation warn 文言の訂正）。
- [iter_03.md](iter_03.md) — Iteration 3（activation 共存例 + hold-out、クリーン）。
- [iter_04.md](iter_04.md) — Iteration 4（最終確認、クリーン＝収束）。
- [SUMMARY.md](SUMMARY.md) — 全イテレーションの総括と結論。

