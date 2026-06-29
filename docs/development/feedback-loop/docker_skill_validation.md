# pixi-docker skill の empirical 検証

新規 Sonnet 実行者 1 体に SKILL.md を読ませ、最小 pixi プロジェクト（python+numpy、
platforms は osx-arm64 のみ）を CI/CD 用 Docker 化させた。挙動指標のみ記録。

## 結果

| 項目 | 結果 |
| --- | --- |
| 成功 | ○（要件 5/5、両 [critical] ○） |
| docker build + run で numpy import | ○（コンテナ内で import 成功、app.py も動作） |
| `pixi install --locked` | ○ |
| マルチステージ・runtime に pixi 無し | ○ |
| `pixi shell-hook` を ENTRYPOINT に | ○ |
| platform/lock 整合（linux-aarch64 追加 + 再lock） | ○（落とし穴を skill 通りに解決） |
| 不明瞭点 | なし |
| 再試行 | 0 |

## 所見

- platform の落とし穴（Apple Silicon の arm64 ビルドに lock の linux-aarch64 が必要）を
  実行者が skill の記述に従って自力で解決＝この skill の最重要ポイントが伝わっている。
- references/ci-and-caching.md の BuildKit cache mount も自発採用（references が
  発見可能）。
- ROS 2 + colcon イメージは Opus が直接ビルド検証済み（コンテナ内で `ros2` と自前
  `py_demo` ノードが overlay 経由で動作）。

## 結論

pixi-docker skill は CI/CD コンテナ化を再現的にこなせる。新規不明瞭点ゼロ。
