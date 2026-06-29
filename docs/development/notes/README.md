# MEMO 索引

pixi-ros2 skill を作る過程の設計判断・調査結果のメモ。Markdown は
[OKF](../../OKF.md) に従う。

## 一覧

- [00_environment_facts.md](00_environment_facts.md) — 実機で検証した環境事実。
- [10_design_decisions.md](10_design_decisions.md) — skill 設計の判断と根拠。
- [20_macos_cpp_pyexc.md](20_macos_cpp_pyexc.md) — macOS C++ ノードの
  `_PyExc_RuntimeError` クラッシュと修正。
- [30_macos_dds.md](30_macos_dds.md) — macOS の DDS discovery 設定。
- [40_pixi_search.md](40_pixi_search.md) — pixi で ROS 2 パッケージを検索する挙動。
- [50_pixi_docker.md](50_pixi_docker.md) — pixi を Docker に載せる（CI/CD）。
- [60_pixi_env_vars.md](60_pixi_env_vars.md) — pixi の環境変数（優先順位・展開・動的値）。
- [70_pixi_storage.md](70_pixi_storage.md) — pixi のストレージ逼迫の診断と整理。
