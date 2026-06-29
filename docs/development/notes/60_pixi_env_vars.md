# pixi の環境変数

`pixi-env-vars` skill の根拠。実機で検証した挙動。

## 使い分け

- **静的値** → `[activation.env]`（例: ROS_DOMAIN_ID, RMW_IMPLEMENTATION, ROS_DISTRO）。
- **動的/計算値** → activation スクリプト（例: `export IP_ADDR=$(ipconfig getifaddr
  en0)`）。静的 toml 文字列では取れない。
- **1 タスクだけ** → そのタスクの `env = { ... }`。

## 検証結果

- `[activation.env]` は `$VAR` 展開可（`CHILD = "$PARENT-world"` → `hello-world`、
  `LIB_PATH = "$CONDA_PREFIX/lib"` 解決）。
- activation スクリプトで動的 `IP_ADDR=192.168.x.x` を活性化時に取得できた。
- 優先順位（高い方が勝つ）:
  `task.env > [activation.env] > activation scripts > 依存のスクリプト > 外部シェル`。
  - task.env の `ROS_DOMAIN_ID=99` が activation.env の `42` に勝つ。
  - activation.env の `42` が外部シェルの `ROS_DOMAIN_ID=7` に勝つ。
- 組み込み変数（CONDA_PREFIX, PIXI_PROJECT_ROOT, PIXI_ENVIRONMENT_NAME 等）は
  外部シェルから上書き不可（`PIXI_ENVIRONMENT_NAME=myname` を外で設定しても
  `pixi run` 内では `default`）。

## 注意

- macOS の `DYLD_*` は activation.env/スクリプトで設定しても SIP に剥がされる
  （[[20_macos_cpp_pyexc]] / [[30_macos_dds]] 参照）。通常変数は影響なし。
- per-platform/feature: `[target.unix.activation]`, `[feature.<f>.activation.env]`。
