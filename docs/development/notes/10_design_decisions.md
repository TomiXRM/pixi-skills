# Skill 設計判断

pixi-ros2 skill を作るうえでの主要な判断とその根拠。

## 配置と FB 手法

- skill 本体は `skills/pixi-ros2/`（SKILL.md + references/）。深掘りは references に
  逃がし、共通パスは SKILL.md 内で自己完結させる（references-descent で `tool_uses`
  が跳ねるのを避ける）。
- 改善は `empirical-prompt-tuning`: 毎回新規 Sonnet subagent に SKILL.md を inline で
  渡して実機実行させ、両面評価 → 最小修正 → 再評価。

## チャンネルと土台

- `pixi init -c robostack-jazzy -c conda-forge`（robostack 優先）。公式 pixi ROS2
  チュートリアル準拠。`setuptools<=58.2.0` ピンは ament_python ビルドに必須。
- activation は初回 build 後に `[activation] scripts = ["install/setup.sh"]`。
  存在しない `install/setup.sh` を指すと毎 `pixi run` が失敗するため順序が重要。

## macOS 固有（実機で確定）

- C++ ノードの `_PyExc_RuntimeError` クラッシュ → CMake で環境の libpython を
  `@rpath` リンク（[[20_macos_cpp_pyexc]] / `20_macos_cpp_pyexc.md`）。
- DYLD_INSERT_LIBRARIES は SIP に剥がされるため activation では効かない。
  逆に **通常の環境変数（ROS_LOCALHOST_ONLY 等）は剥がされない** ので、DDS の
  discovery 修正が env 変数なら `[activation.env]` で自動適用できる。
- DDS プロセス間 discovery の既定不通問題 → `30_macos_dds.md` で設定を確定する。

## 環境衛生

- このマシンでは別プロジェクト（Sushi-maker）の ROS2 が domain 0 で常時稼働。
  検証・subagent 実行は必ず隔離 `ROS_DOMAIN_ID`（42 等）+ 隔離ディレクトリで行う。
- `ros2` CLI/daemon は macOS で重く時々ハングする。検証は CLI/daemon に依存しない
  rclpy 直叩き + プロセス内タイムアウトで行うと安定する。
