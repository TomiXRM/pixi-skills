# pixi-env-vars skill の empirical 検証

新規 Sonnet 実行者 1 体に SKILL.md を読ませ、依存なしの最小プロジェクトで env var
設定タスク（静的 + 動的 + task 上書き + 優先順位確認）を実機実行させた。

## 結果

| 項目 | 結果 |
| --- | --- |
| 成功 | ○（要件 5/5、両 [critical] ○） |
| 静的 `[activation.env]`（ROS_DOMAIN_ID/RMW/ROS_DISTRO） | ○ 反映確認 |
| 動的 `IP_ADDR`（activation スクリプト） | ○ 実 IP 取得確認 |
| task.env 優先（99 vs activation 42） | ○ 確認 |
| pixi の仕組みのみ使用 | ○ |
| 不明瞭点 | なし |
| 再試行 | 0 |

## 見つけて直した点

- SKILL.md の activation スクリプト例に **静的値 ROS_DISTRO を混入**させていた
  （「動的→スクリプト / 静的→activation.env」の原則と軽く矛盾）。実行者がこれを
  見抜き正しく activation.env に置いた。→ スクリプト例を動的 IP_ADDR のみに修正し、
  「静的値はここに書かない」と明記。

## 結論

env-vars skill は再現的に正しく設定できる。唯一の軽微な不整合は修正済み。
