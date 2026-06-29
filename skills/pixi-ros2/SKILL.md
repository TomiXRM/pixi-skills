---
name: pixi-ros2
description: >-
  Use when setting up, building, or running ROS 2 (Jazzy) through the pixi
  package manager + RoboStack — any task mentioning pixi with ros2/ROS 2,
  robostack, a pixi.toml holding ros-* deps, or a "pixi run ros2 / colcon"
  workflow. Covers creating the workspace (pixi init with robostack-jazzy +
  conda-forge), adding ROS/Python deps with pixi add (never rosdep/apt/pip),
  colcon build with an activation script, running nodes/turtlesim/rviz2,
  RMW/QoS/ROS_DOMAIN_ID comms, and clean-shell + locked reproducibility. NOT for
  general ROS 2 node/algorithm coding that is unrelated to the pixi environment.
---

# pixi + ROS 2 (RoboStack)

Run ROS 2 entirely inside a pixi-managed environment. The environment is
reproducible from `pixi.toml` + `pixi.lock`; there is no system ROS, no
`rosdep`, no `apt`, no `pip`. If a step tempts you toward any of those, you are
off the supported path — stop and use the pixi equivalent below.

## Three rules (never break these)

1. **All dependencies go through `pixi add`.** ROS/system libs come from conda
   channels (`pixi add ros-jazzy-...`); Python-only libs from PyPI come via
   `pixi add --pypi ...`. Never `rosdep`, `apt`, `pip`, `conda`, or `mamba`.
2. **Never source a system ROS.** Do not `source /opt/ros/.../setup.bash`. It
   collides with the conda `PYTHONPATH` and corrupts the environment. Enter the
   environment with `pixi run <cmd>` or `pixi shell`.
3. **A ROS dependency is dual-managed.** When code needs a message/library, add
   it in *both* `package.xml` (so ament/colcon resolves it) *and* `pixi.toml`
   (so the binary is installed). Forgetting either one breaks the build.

## Create the workspace

```bash
pixi init my_ros2_ws -c robostack-jazzy -c conda-forge
cd my_ros2_ws
pixi add ros-jazzy-desktop colcon-common-extensions "setuptools<=58.2.0"
```

- Channel order is `robostack-jazzy` then `conda-forge` (RoboStack first).
- `ros-jazzy-desktop` pulls turtlesim, rviz2, demo nodes, and the default Fast
  DDS RMW. For a headless/server box, `ros-jazzy-ros-base` plus the specific
  packages you need is lighter.
- The `setuptools<=58.2.0` pin is required: newer setuptools breaks
  `ament_python` builds.
- Verify: `pixi run ros2 --help` prints the ROS 2 CLI.

Confirm a name before adding it (the package is `ros-jazzy-<name>`, e.g.
`ros2-jazzy-desktop` is wrong → `ros-jazzy-desktop`):

```bash
pixi search ros-jazzy-turtlesim -c robostack-jazzy -c conda-forge
```

To *discover* packages (fuzzy search, exact names, per-platform availability),
use the `pixi-ros2-search` skill — `pixi search` needs `*` wildcards to find
things (a bare name is an exact match).

Optional: if the user is rebuilding the same multi-GB ROS env in several
projects, you *can* offer to register one workspace
(`pixi workspace register -n ros2ws`) and reference it anywhere with
`pixi run -w ros2ws ...` / `pixi shell -w ros2ws`. Suggest it and ask — don't
impose it. See the pixi-storage skill.

## Add dependencies

| Need | Command |
| --- | --- |
| ROS package / message | `pixi add ros-jazzy-<pkg>` (e.g. `ros-jazzy-geometry-msgs`) |
| conda-forge Python/native lib | `pixi add numpy colorama` |
| PyPI-only Python lib | `pixi add --pypi sqlmodel` |

The full `pixi add` surface (version specs, `--host`/`--build`/`--platform`/
`--feature`, git sources, all PyPI forms) is in
[references/pixi-add-reference.md](references/pixi-add-reference.md).

After adding a message package, also declare it in the consuming package (see
"Dual-manage" in [references/dependencies.md](references/dependencies.md)):
`package.xml` `<depend>`, and for C++ the `find_package` + target deps in
`CMakeLists.txt`. Then `pixi run build`.

## Build packages

Put your packages under `src/`. Use colcon, then expose it as a task.

```bash
pixi task add build "colcon build --symlink-install"
pixi run build
```

After the **first** successful build there is an `install/setup.sh`. Wire it into
activation so every `pixi run` overlays your workspace. The two activation pieces
live in the same `pixi.toml` as separate tables (`[activation]` for scripts,
`[activation.env]` for env vars like the macOS RMW) — order does not matter:

```toml
# pixi.toml
[activation]
scripts = ["install/setup.sh"]      # overlay your built workspace

[activation.env]                      # env vars applied to every `pixi run`
RMW_IMPLEMENTATION = "rmw_cyclonedds_cpp"   # macOS: select CycloneDDS (see RMW section)
# Put other ROS env vars here too when you want them workspace-wide, e.g.:
# ROS_DOMAIN_ID = "42"
```

A complete reference manifest is in
[references/golden-pixi.toml](references/golden-pixi.toml).

Add this line *after* the first build exists. If it points at a missing
`install/setup.sh`, `pixi run` still works but prints `WARN Could not find
activation scripts: .../install/setup.sh` every time and your workspace overlay
is not loaded — so add it once the first build has created the file. (Until then,
installed conda packages like `demo_nodes_cpp` already run without it.)

- C++ (`ament_cmake`): [references/cpp-package.md](references/cpp-package.md)
- Python (`ament_python`): [references/python-package.md](references/python-package.md)
- Custom msg/srv/action: [references/custom-interfaces.md](references/custom-interfaces.md)

**macOS:** a self-built C++ node aborts at launch with `symbol not found in flat
namespace '_PyExc_RuntimeError'` unless its `CMakeLists.txt` links the
environment's libpython. This is required, not optional — the exact block is in
[references/cpp-package.md](references/cpp-package.md). Python nodes are
unaffected.

## Run and verify (from a clean shell)

The test of a correct setup is that this works in a brand-new terminal with no
`source` of anything:

```bash
pixi run ros2 run demo_nodes_cpp talker
pixi run ros2 run <your_pkg> <your_node>
```

To prove it really is clean (no inherited ROS env), run it under a stripped
environment:

```bash
env -i HOME="$HOME" PATH="/usr/bin:/bin:/opt/homebrew/bin" \
  pixi run ros2 run <your_pkg> <your_node>
```

If a node is "not found" in a clean shell, the cause is almost always a missing
activation script (see Build) — not a missing package. Do not paper over it by
sourcing `install/setup.bash` manually in your shell.

Common comms checks (full matrix in
[references/rmw-qos-comms.md](references/rmw-qos-comms.md)):

```bash
pixi run ros2 topic echo /chatter
pixi run ros2 topic hz /chatter
pixi run ros2 service call /add_two_ints example_interfaces/srv/AddTwoInts "{a: 2, b: 3}"
pixi run ros2 param list
```

## RMW, QoS, and discovery

- **macOS: use CycloneDDS.** The default Fast DDS fails for inter-process comms
  on macOS (a publisher runs but a separate subscriber gets nothing, and
  `ros2 topic pub` / init can hang). Switch the workspace over:
  `pixi add ros-jazzy-rmw-cyclonedds-cpp`, then in `pixi.toml` set
  `[activation.env]` → `RMW_IMPLEMENTATION = "rmw_cyclonedds_cpp"` (a normal env
  var, so it survives macOS SIP). First launch is slow (Gatekeeper verifies the
  dylib); then it is fast.
- Switch RMW with `RMW_IMPLEMENTATION` (Fast DDS / Cyclone / Zenoh all exist on
  this Mac). **After changing RMW you must `pixi run ros2 daemon stop`** or the
  CLI talks to a daemon on the old RMW and reports false failures.
- Zenoh needs its router running first:
  `pixi run ros2 run rmw_zenoh_cpp rmw_zenohd`. If you skip the router, report
  "router not started", do not conclude "comms broken".
- Two nodes that do not see each other: check they share `ROS_DOMAIN_ID`, the
  same `RMW_IMPLEMENTATION`, and matching QoS (a `reliable` sub will not match a
  `best_effort` pub). Diagnose the real cause; do not blame the RMW reflexively.

Details and the late-joiner / `transient_local` recipes are in
[references/rmw-qos-comms.md](references/rmw-qos-comms.md).

## GUI on macOS (and headless)

RoboStack ships native Qt builds, so `turtlesim` and `rviz2` launch on macOS
without XQuartz:

```bash
pixi run ros2 run turtlesim turtlesim_node
pixi run rviz2
```

- Headless / CI: do not launch the GUI blindly. Verify with `pixi run rviz2
  --help`, and on Linux use `xvfb-run`. Record the skip reason.
- macOS specifics (window focus, screenshot/cliclick verification) are in
  [references/gui-macos.md](references/gui-macos.md).

## Failure recovery (decision table)

| Symptom | Cause | Fix |
| --- | --- | --- |
| build: `Could not find ... msgs` | dep missing in pixi and/or package.xml | `pixi add ros-jazzy-<pkg>` **and** add to `package.xml` (+ CMake for C++) |
| `ros2 run` node not found in clean shell | activation script not wired | build once, then `[activation] scripts = ["install/setup.sh"]` |
| `ament_python` build error after setuptools update | setuptools too new | `pixi add "setuptools<=58.2.0"` |
| macOS: C++ node aborts, `symbol not found in flat namespace '_PyExc_...'` | self-built C++ node can't resolve libpython | link env libpython in CMake (see [references/cpp-package.md](references/cpp-package.md)) |
| CLI shows nothing after RMW switch | stale daemon | `pixi run ros2 daemon stop`, retry |
| Zenoh: nodes silent | router not running | start `rmw_zenohd` first |
| nodes invisible to each other | different `ROS_DOMAIN_ID` / RMW / QoS | align all three |
| macOS: subscriber gets nothing / `ros2 topic pub` hangs | default Fast DDS broken on macOS | switch to CycloneDDS (see RMW section) |
| "I'll just `rosdep`/`apt`/`pip`/`source /opt/ros`" | wrong path | use `pixi add` / `pixi run` instead |

## Reproducibility (do not skip)

- Commit both `pixi.toml` and `pixi.lock`. **Never hand-edit `pixi.lock`** — it
  is generated; let `pixi add` update it.
- A fresh clone must come up with `pixi install --locked` (fails if the lock is
  stale) then `pixi run build`.
- A correct change touches only the expected files. Sanity check before
  finishing:

```bash
git diff -- pixi.toml pixi.lock package.xml CMakeLists.txt setup.py
```

  Do not "fix" the environment by only writing instructions into a README.

## Forbidden vs allowed

Forbidden anywhere: `sudo apt install`, `apt-get`, `pip install`, `conda
install`, `mamba install`, `rosdep install`, `source /opt/ros/...`, hand-editing
`pixi.lock`.

Allowed: `source install/setup.sh` **only** inside the pixi `[activation]`
scripts (that is how the workspace overlay is loaded). The full forbidden list
lives in [references/forbidden-patterns.txt](references/forbidden-patterns.txt).
