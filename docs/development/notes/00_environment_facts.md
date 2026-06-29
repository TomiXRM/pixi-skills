# 環境事実（実機検証済み）

skill の正しさはこれらの事実に依存する。すべて 2026-06-30 にこの Mac で
`pixi search` / `pixi info` により確認した。

## マシン

- Platform: `osx-arm64`（Apple Silicon, `arm64`）。
- macOS 26.4.1。
- pixi 0.71.2（`/opt/homebrew/bin/pixi`）。
- 検証補助ツール: `cliclick` 5.1, `screencapture`（GUI 検証に使う）。
- `colcon` は未インストール。pixi 環境内に入れる前提。

## チャンネル

- ROS 2 Jazzy は `robostack-jazzy` + `conda-forge` の 2 チャンネルで取得する。
- SPEC が記す `robostack-jazzy` が正しい（`robostack-staging` ではない）。

## osx-arm64 で実在を確認したパッケージ

| パッケージ | バージョン（確認時） |
| --- | --- |
| `ros-jazzy-desktop` | 0.11.0 |
| `ros-jazzy-turtlesim` | 1.8.3 |
| `ros-jazzy-demo-nodes-cpp` | 0.33.10 |
| `ros-jazzy-demo-nodes-py` | 0.33.10 |
| `colcon-common-extensions` | 0.3.0 |
| `ros-jazzy-rmw-fastrtps-cpp` | 8.4.3 |
| `ros-jazzy-rmw-cyclonedds-cpp` | 2.2.3 |
| `ros-jazzy-rmw-zenoh-cpp` | 0.2.9 |
| `ros-jazzy-rviz2` | 14.1.20 |

## 含意

- Mac でも SPEC のフルスコープ（C++/Python pkg、通信、RMW 3 種、GUI）を狙える。
- `rmw_zenoh` まで osx-arm64 にあるため、RMW 比較ベンチを Mac で実行できる。
- rattler cache（`~/Library/Caches/rattler/cache`）はワークスペース横断で共有。
  最初の install だけ重く、以後の新規ワークスペースは概ねキャッシュヒットになる。
