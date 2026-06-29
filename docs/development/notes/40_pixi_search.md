# pixi で ROS 2 パッケージを検索する

`pixi-ros2-search` skill の根拠。実機で確認した `pixi search` の挙動。

## 基本

```bash
pixi search "ros-jazzy-*<pattern>*" -c robostack-jazzy -c conda-forge --platform osx-arm64
```

- RoboStack の ROS 2 パッケージは conda パッケージなので `pixi search` で見つかる。
- **発見にはワイルドカード必須**: 裸名は完全一致。`ros-jazzy-rviz` は 0 件
  （実体は `ros-jazzy-rviz2`）。`*` を付けて `ros-jazzy-rviz*` とする。
- 中間ワイルドカードも可（`ros-jazzy-*moveit*`）。
- **`--limit-packages -1` を付ける**: 付けないと既定で **5 件** に切り詰められ、
  発見結果が実際より小さく見える（サイレント切り詰め）。`0` は不可、`-1` が無制限。
  empirical 検証で実行者が発見した重要点。
- ワークスペース内なら `-c` 省略可（`pixi.toml` のチャンネルを自動使用）。
- `--platform`（osx-arm64 / linux-64 / win-64 / linux-aarch64）で OS 別の有無を確認。
  macOS は Linux より利用可能パッケージが少ない。

## 名前マッピング（ROS ↔ conda）

- `ros-<distro>-` を前置（`ros2-...` は誤り）。
- `_` を `-` に：`geometry_msgs` → `ros-jazzy-geometry-msgs`、
  `rmw_cyclonedds_cpp` → `ros-jazzy-rmw-cyclonedds-cpp`。

## 検索 vs インストール済み

- `pixi search` … チャンネルから入れられるもの。
- `pixi list | grep ros-jazzy-` … この環境に既に入っているもの。
- PyPI のみのライブラリは `pixi search` の対象外（pypi.org を見て
  `pixi add --pypi`）。

## 一覧（ブラウズ用）

- RoboStack の per-package × per-platform 表:
  <https://github.com/RoboStack/robostack.github.io/blob/master/docs/jazzy.md>

## ヘルパー

`skills/pixi-ros2-search/scripts/ros2_pkg_search.sh <pattern> [distro] [platform]`
が `*` 付与・`_`→`-` 変換・チャンネル付与をまとめて行う。
