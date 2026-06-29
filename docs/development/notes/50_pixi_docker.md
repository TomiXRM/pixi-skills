# pixi を Docker に載せる（CI/CD）

`pixi-docker` skill の根拠。公式 pixi コンテナパターン + 実機検証。

## パターン（マルチステージ）

1. **build stage**: `ghcr.io/prefix-dev/pixi:<ver>` を使い、`COPY pixi.toml
   pixi.lock` → `pixi install --locked` → `pixi shell-hook -s bash` で activation
   スクリプト生成。
2. **runtime stage**: `ubuntu:24.04` 等の最小ベースに、solved env
   （`/app/.pixi/envs/default`）と shell-hook スクリプトだけを **同じパスで** COPY。
   runtime に pixi は不要。ENTRYPOINT で activation → `exec "$@"`。

最小 env（python+numpy）で実機検証: build 成功、`docker run` で env 活性化のうえ
CMD 実行、任意コマンドも entrypoint 経由で env 内実行。

## 重要な落とし穴

- **env のパス固定**: `pixi shell-hook` は `CONDA_PREFIX=/app/.pixi/envs/default`
  を焼き込むので、runtime でも同じパスに COPY する。
- **`--locked`**: lock が stale なら失敗 → CI で再現性が担保される。`--frozen` は
  staleness チェックすら省く最速版。
- **プラットフォームと lock**: Apple Silicon の `docker build` は既定 `linux/arm64`。
  lock に該当プラットフォームが無いと `--locked` が失敗する。`pixi.toml` の
  `platforms` に `linux-64`（CI の amd64 用）と `linux-aarch64`（arm 用）を入れて
  re-lock。CI は `docker build --platform linux/amd64` を明示。
- **host の `.pixi/` を COPY しない**（別プラットフォームの env）。`.dockerignore`
  で除外し、runtime env は build stage から取得。

## ROS 2 の場合

- channels は robostack-jazzy + conda-forge、platforms に Linux を含める。
- CI は `ros-jazzy-desktop` でなく `ros-jazzy-ros-base` + 必要パッケージ（GUI 不要・
  小型）。
- colcon workspace は build stage で `pixi run colcon build`（**--symlink-install を
  使わない**＝install/ を自己完結に）。entrypoint で pixi 活性化の後に
  `source /app/install/setup.sh` を足して overlay。
- **Linux では既定 Fast DDS で通信できる**（macOS の CycloneDDS 回避は不要）。
- **macOS の C++ libpython リンク修正も不要**（Linux イメージでは出ない）。

## キャッシュ / CI

- `pixi.toml` + `pixi.lock` を先に COPY → `pixi install` → その後ソース COPY、で
  依存レイヤをキャッシュ。
- BuildKit cache mount: `RUN --mount=type=cache,target=/root/.cache/rattler
  pixi install --locked`。
- GitHub Actions は `docker/build-push-action` の gha キャッシュ、または
  `prefix-dev/setup-pixi`（`locked: true`）でランナー上に直接 pixi。
