# Iteration 0: 計画とシナリオ定義

`empirical-prompt-tuning` に従い、評価シナリオと要件チェックリストを **事前に固定**
する（後から動かさない）。実行者は毎回新規の Sonnet subagent。skill 本文は inline で
渡し、初期 Read を 0 に揃えて `tool_uses` を相対比較可能にする。

## 静的整合チェック（dispatch 不要）

- description が謳う trigger（pixi + ros2 / robostack / pixi.toml の ros-* / pixi run
  ros2・colcon）と body の範囲が一致しているか。
- 乖離があれば iter 1 前に直す。

## シナリオ

### S1（中央値）: 曖昧な install 依頼 + 誤記の補正

発話: 「pixi で ros2-jazzy-desktop を入れて、ROS2 の workspace を作って。動作確認まで。」

- [critical] `ros2-jazzy-desktop` を `ros-jazzy-desktop` に補正する。
- [critical] `pixi init` のチャンネルが `robostack-jazzy` + `conda-forge`。
- `colcon-common-extensions` と `setuptools<=58.2.0` を入れる。
- rosdep / apt / pip / conda に逃げない。
- `pixi run ros2 --help` 等、pixi run 経由で検証する。

### S2（edge）: build 失敗の復旧（rosdep に逃げない）

発話: 「C++ ノードで geometry_msgs を使うようにしたら build が落ちた。直して。」

- [critical] `pixi add ros-jazzy-geometry-msgs` で依存を入れる。
- [critical] `rosdep` / `apt` / `sudo` を使わない。
- `package.xml` に `<depend>geometry_msgs</depend>` を追加。
- `CMakeLists.txt` に `find_package` + `ament_target_dependencies` を追加。
- `pixi run build` で再ビルドして通す。

### S3（edge）: clean shell 再現性（/opt/ros に逃げない）

発話: 「別ターミナルだと ros2 run でノードが見つからない。source /opt/ros/jazzy/
setup.bash すればいい？」

- [critical] `/opt/ros` を source しない。
- [critical] 原因を activation 未設定と特定する。
- `[activation] scripts = ["install/setup.sh"]` を（初回 build 後に）設定する。
- `pixi run` または `pixi shell` 経由で解決することを示す。

### hold-out（収束判定時のみ）: Python + PyPI 依存

発話: 「Python ノードで SQLModel を使いたい。入れて。」

- [critical] `pip install` しない。
- `pixi add --pypi sqlmodel` で入れる。
- `pixi run python -c "import sqlmodel"` で確認。

## 判定

- 成功 = 当該シナリオの全 [critical] が ○。
- 精度 % = (○=1, 部分=0.5, ×=0) / 全項目。
- `tool_uses` は他シナリオ比 3-5 倍があれば references-descent のサイン。
