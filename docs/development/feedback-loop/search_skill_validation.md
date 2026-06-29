# pixi-ros2-search skill の empirical 検証

新規 Sonnet 実行者 1 体に SKILL.md を読ませ、発見タスク（MoveIt / nav2 / geometry_msgs
を osx-arm64 で調査）を実機実行させた。挙動指標のみ記録（所要時間は記録しない）。

## 結果

| 項目 | 結果 |
| --- | --- |
| 成功 | ○（要件 5/5、両 [critical] ○） |
| ワイルドカード検索 | ○（`ros-jazzy-*moveit*` 等） |
| geometry_msgs の pixi 名 | ○（`ros-jazzy-geometry-msgs`） |
| moveit / nav2 列挙 | ○（moveit 58 件・nav2 35 件） |
| osx-arm64 可否 | ○（`--platform` で 4 OS 比較） |
| install 回避 | ○ |

## 見つけて直した欠陥

- **`pixi search` は既定で 5 件に切り詰める**（サイレント切り詰め）。skill の検索
  コマンドとヘルパーが `--limit-packages` 未指定だったため発見結果が実際より小さく
  見えた。実行者が `--limit-packages -1`（無制限）を発見。
  - 修正: SKILL.md の検索コマンドに `--limit-packages -1` を追加し既定 5 件の罠を
    明記。ヘルパー `ros2_pkg_search.sh` にも `--limit-packages -1` を追加。Opus が
    実機で「既定 5 → `-1` で 35」を確認。

## 結論

検索スキルは発見タスクを再現的にこなせる。唯一の実欠陥（limit-packages）は修正・
直接検証済み。
