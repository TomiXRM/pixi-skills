# Dependencies: dual-manage `package.xml` + `pixi.toml`

> For the full `pixi add` command surface (version specs, `--host`/`--build`/
> `--platform`/`--feature`, git sources, all PyPI forms), see
> [pixi-add-reference.md](pixi-add-reference.md).


A ROS dependency lives in two ledgers. Update both or the build breaks.

- `package.xml` (and `CMakeLists.txt` for C++) tells ament/colcon what the
  package needs at build/link time.
- `pixi.toml` (and the generated `pixi.lock`) tells pixi what binary to install.

## Worked example: add `geometry_msgs` to a C++ node

```bash
pixi add ros-jazzy-geometry-msgs      # 1) install the binary (updates lock)
```

```xml
<!-- 2) package.xml -->
<depend>geometry_msgs</depend>
```

```cmake
# 3) CMakeLists.txt
find_package(geometry_msgs REQUIRED)
ament_target_dependencies(talker rclcpp std_msgs geometry_msgs)
```

```bash
pixi run build                        # 4) rebuild
```

Skip step 1 and the build fails with "Could not find geometry_msgs". Skip steps
2–3 and the build fails the same way even though the binary is installed. The
fix for a missing-message build error is always `pixi add ros-jazzy-<pkg>` +
the `package.xml`/CMake edit — never `rosdep`, never `apt`.

## Naming

- The conda package is `ros-jazzy-<name-with-hyphens>`; the ROS package name in
  `package.xml` uses underscores: `ros-jazzy-geometry-msgs` ↔ `geometry_msgs`.
- A common mistake is `ros2-jazzy-...`; the correct prefix is `ros-jazzy-...`.
- Confirm a name exists for this platform before adding it:

```bash
pixi search ros-jazzy-geometry-msgs -c robostack-jazzy -c conda-forge
```

- Full availability matrix (note: macOS has fewer packages than Linux):
  <https://github.com/RoboStack/robostack.github.io/blob/master/docs/jazzy.md>

## Python dependencies

- conda-forge first when available: `pixi add numpy colorama`.
- PyPI-only: `pixi add --pypi sqlmodel`. Never `pip install`.
- A pure-Python runtime dep used by a node can be declared in `package.xml`
  with `<depend>python3-<name></depend>` if a rosdep key exists, but for pixi
  workspaces the source of truth is `pixi.toml`; the binary must be installed
  via `pixi add`.
