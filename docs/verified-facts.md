# Verified facts the skills depend on

The non-obvious facts behind the skills, each established by running it on a real
machine (macOS / Apple Silicon, pixi 0.71.x, ROS 2 Jazzy via RoboStack). Full
detail and the validation logs live in [development/](development/). No
machine-dependent numbers are recorded here on purpose.

[TOC]

## Foundation

- ROS 2 Jazzy installs via the `robostack-jazzy` + `conda-forge` channels
  (RoboStack first). This works on `osx-arm64`, including turtlesim, rviz2, the
  demo nodes, and all three RMWs.
- `ros-jazzy-desktop` is the heavy metapackage; `ros-jazzy-ros-base` + specific
  packages is the lean choice (CI/headless).
- `setuptools<=58.2.0` is required for `ament_python` builds.

## pixi behaviour

- On a pixi upgrade, the lockfile format can bump (e.g. v6→v7); run `pixi lock`
  to migrate.
- pixi 0.71 defaults `run-post-link-scripts = false` (a skipped post-link script
  is usually harmless; enable per-project if a package needs it).
- A `[activation] scripts` entry pointing at a missing file only **warns** on
  `pixi run` (the overlay is not loaded); it does not hard-fail. Add it after the
  first build creates `install/setup.sh`.
- `pixi search` is an exact match unless you use `*` wildcards, and it truncates
  to 5 results unless you pass `--limit-packages -1`.

## macOS gotchas (the OS the user flagged)

- **Self-built C++ nodes crash at launch** with `symbol not found in flat
  namespace '_PyExc_*'` — the `*__rosidl_generator_py` dylibs reference libpython
  via a flat namespace. Fix: link the **env's** libpython in `CMakeLists.txt`
  (pin discovery to `$CONDA_PREFIX` so it is `@rpath/libpython…`, not Homebrew).
- **Default Fast DDS fails for inter-process comms on macOS** (publisher runs,
  separate subscriber gets nothing; `ros2 topic pub`/`rclpy.init` can hang). Use
  **CycloneDDS**: `ros-jazzy-rmw-cyclonedds-cpp` + `[activation.env]`
  `RMW_IMPLEMENTATION = "rmw_cyclonedds_cpp"`.
- **`DYLD_*` env vars are stripped by macOS SIP** when pixi launches a child, so
  they cannot be delivered via `[activation.env]` or activation scripts. Ordinary
  vars (`ROS_DOMAIN_ID`, `RMW_IMPLEMENTATION`) are unaffected.
- `setsid` and `timeout` are not present by default; killing a `ros2 run` PID
  leaves the node orphaned — kill by pattern/PID. The CLI/daemon is slow on
  macOS; test comms with plain rclpy pub/sub on an in-process timer writing to a
  file, on an isolated `ROS_DOMAIN_ID`.

## Communication

- `ROS_DOMAIN_ID`: the same id communicates; different ids are isolated (use it
  to keep concurrent ROS workloads from cross-talking).
- After switching `RMW_IMPLEMENTATION`, reset the daemon (`ros2 daemon stop`).
  Zenoh needs its router (`rmw_zenohd`) before nodes.

## Environment variables

- Precedence (high→low): `task.env` > `[activation.env]` > activation scripts >
  dependencies' activation > the outside shell.
- `[activation.env]` expands `$VAR` (e.g. `$CONDA_PREFIX`); static values go
  here. Dynamic/computed values (host IP, hostname) go in an activation script.
- `PIXI_*` and `CONDA_PREFIX` built-ins cannot be overridden from the outside
  shell.

## Docker / CI

- Multi-stage: build stage (`ghcr.io/prefix-dev/pixi`) `pixi install --locked` +
  `pixi shell-hook`; runtime stage (`ubuntu:24.04`) copies only the env (same
  path) + the hook → no pixi in the runtime image.
- The lock must contain the container's platform or `--locked` fails:
  Apple-Silicon `docker build` defaults to `linux/arm64` (needs `linux-aarch64`),
  CI runners are amd64 (needs `linux-64`).
- For ROS 2: build colcon with plain `colcon build` (not `--symlink-install`) so
  `install/` is self-contained; the entrypoint sources `install/setup.sh` after
  activation. On Linux the default Fast DDS works (the macOS fixes are not needed).

## Custom interfaces

- A `msg`/`srv`/`action` package's `package.xml` must use valid format-3 tags:
  `rosidl_default_runtime` is an `<exec_depend>`, **not** `<dependency>` (the
  latter is rejected).

## Storage

- A pixi env hardlinks its files from the rattler cache **only on the same
  volume**; on a different volume (e.g. `/tmp`, external disk) it is a full copy,
  so many such envs multiply disk use.
- On macOS APFS, same-volume envs may share blocks with the cache via clonefile
  (COW), so a naive `dua`/`du` sum is an upper bound.
- Reclaim with `pixi clean cache` (re-downloaded later) or by removing a
  regenerable env (`pixi clean` / `rm -rf .pixi` then `pixi install`). To avoid
  duplication entirely, one workspace can be registered globally
  (`pixi workspace register`) and shared via `pixi run -w <name>` — offer it,
  don't impose it.
