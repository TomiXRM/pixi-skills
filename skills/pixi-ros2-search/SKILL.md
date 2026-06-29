---
name: pixi-ros2-search
description: >-
  Use to DISCOVER or VERIFY which ROS 2 packages are installable via pixi +
  RoboStack before adding them — finding a package, looking up its exact conda
  name, or checking platform availability. Triggers: "is there a pixi/robostack
  package for X", "what is the pixi name for <ros_pkg>", "search ROS 2 packages
  in pixi", "which ROS 2 nav2/moveit/rmw packages can I pixi add", "is <pkg>
  available on macOS / osx-arm64 / linux". For actually creating a workspace,
  adding deps, building, or running, use the pixi-ros2 skill instead.
---

# Search pixi-installable ROS 2 packages

RoboStack ROS 2 packages are conda packages, so `pixi search` finds them. Use
this to answer "does a pixi package exist for X, what is its exact name, and is
it available on my platform?" before you `pixi add` it.

## The one command

```bash
pixi search "ros-jazzy-*<pattern>*" -c robostack-jazzy -c conda-forge \
  --platform osx-arm64 --limit-packages -1
```

- **Wildcards are required for discovery.** A bare name is an *exact* match:
  `pixi search ros-jazzy-rviz` returns nothing (the package is `ros-jazzy-rviz2`).
  Use `*` to find things: `pixi search "ros-jazzy-rviz*"`.
- **Pass `--limit-packages -1` (no limit).** Without it `pixi search` silently
  truncates to **5** packages, so a discovery search looks far smaller than it
  is. (`-l/--limit` similarly caps versions-per-package; `--limit-packages 0`
  shows nothing — use `-1`.)
- Swap the distro in both the query and the channel: `ros-humble-*`/
  `robostack-humble`, `ros-jazzy-*`/`robostack-jazzy`, etc.
- Inside a pixi workspace you can omit `-c` — `pixi search "ros-jazzy-nav2*"`
  uses the channels already in `pixi.toml`.

## Name mapping (ROS ↔ conda)

The ROS package name uses underscores; the conda/pixi name uses hyphens and a
`ros-<distro>-` prefix:

```text
geometry_msgs   ->  ros-jazzy-geometry-msgs
demo_nodes_cpp  ->  ros-jazzy-demo-nodes-cpp
rmw_cyclonedds_cpp -> ros-jazzy-rmw-cyclonedds-cpp
```

A common mistake is `ros2-jazzy-...`; the correct prefix is `ros-jazzy-...`.

## Helper script

[scripts/ros2_pkg_search.sh](scripts/ros2_pkg_search.sh) wraps the pattern with
`*`, converts `_`→`-`, and adds the channels:

```bash
bash scripts/ros2_pkg_search.sh nav2 jazzy osx-arm64   # fuzzy find, specific platform
bash scripts/ros2_pkg_search.sh geometry_msgs          # underscores ok, current platform
bash scripts/ros2_pkg_search.sh rmw                    # list all rmw implementations
```

## Platform availability

macOS has fewer packages than Linux, so always check the platform you target:

```bash
# does this package exist for each platform?
for p in linux-64 osx-arm64 win-64 linux-aarch64; do
  echo "== $p =="; pixi search "ros-jazzy-rmw-zenoh-cpp" -c robostack-jazzy -c conda-forge --platform "$p" \
    2>/dev/null | grep -E "^ros-jazzy-rmw-zenoh-cpp" | head -1 || echo "  (not available)"
done
```

The full availability matrix (per package × platform) is browsable here:
<https://github.com/RoboStack/robostack.github.io/blob/master/docs/jazzy.md>
(see [references/platforms-and-names.md](references/platforms-and-names.md)).

## Search (channel) vs installed (env)

- `pixi search ...` → what *can* be installed from the channels.
- `pixi list | grep ros-jazzy-` → what is *already installed* in this workspace.
- A found package is added with `pixi add ros-jazzy-<name>` (see the pixi-ros2
  skill). Confirm the exact name from search first to avoid a failed add.

## PyPI packages

`pixi search` covers conda/RoboStack only. For Python-only libraries there is no
`pixi search` — check <https://pypi.org> and add with `pixi add --pypi <name>`.

## Distro note

The same pattern works for other ROS 2 distros by changing the prefix/channel
(`ros-humble-*` + `robostack-humble`). Pick the distro your workspace targets.
