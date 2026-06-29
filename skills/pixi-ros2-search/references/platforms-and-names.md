# Platforms, names, and the availability matrix

## Platforms RoboStack builds for

`linux-64`, `linux-aarch64`, `osx-64`, `osx-arm64`, `win-64` (and an
experimental `emscripten-wasm32`). Coverage is widest on Linux; macOS and
Windows have notably fewer packages. Always pass `--platform` for the target you
care about — a package present on `linux-64` may be absent on `osx-arm64`.

## Browsable availability matrix

The RoboStack docs publish a per-package × per-platform table (✓/✗ with
versions):

- Jazzy: <https://github.com/RoboStack/robostack.github.io/blob/master/docs/jazzy.md>
- Swap `jazzy.md` for `humble.md`, `kilted.md`, etc. for other distros.

Use this to browse what exists; use `pixi search` to confirm the exact current
name/version for your platform.

## ROS ↔ conda name rules

- Prefix with `ros-<distro>-` (e.g. `ros-jazzy-`). Not `ros2-...`.
- Replace `_` with `-`: `ros2_control` → `ros-jazzy-ros2-control`,
  `tf2_ros` → `ros-jazzy-tf2-ros`.
- Metapackages exist too: `ros-jazzy-desktop`, `ros-jazzy-ros-base`,
  `ros-jazzy-perception`.

## Reading `pixi search` output

- A bare query is an exact match; wrap with `*` to discover
  (`"ros-jazzy-*moveit*"`).
- Listing mode shows `name (N versions)`; an exact single hit shows the full
  version/build/URL block, which gives you the precise build string and download
  URL if you need them.
- `--platform` filters to that platform's builds only.
