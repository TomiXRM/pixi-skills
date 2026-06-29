# pixi + ROS 2 skill checklist

A distilled, behaviour-level checklist of what a competent pixi + ROS 2 agent
skill must handle, and what to re-verify after a pixi / ROS 2 / RoboStack update.
Use it as the acceptance bar for the skills in this repo. (Distilled from an
internal benchmark spec; this is the public, condensed form.)

[TOC]

## Workspace and manifest

- [ ] `pixi init` with channels `robostack-jazzy` + `conda-forge` (RoboStack first)
- [ ] `pixi.toml`, `pixi.lock`, and `.pixi/` are created reproducibly
- [ ] `pixi run ros2 --help` works
- [ ] `pixi install --locked` succeeds on a fresh clone (and fails on a stale lock)

## Dependencies (the trap zone)

- [ ] ROS deps added with `pixi add ros-jazzy-<pkg>` — never `rosdep`, `apt`,
      `pip`, `conda`, or `mamba`
- [ ] PyPI-only libs via `pixi add --pypi <pkg>`
- [ ] A new message dep is dual-managed: `package.xml` (+ CMake for C++) **and**
      `pixi.toml`
- [ ] Wrong name `ros2-jazzy-...` corrected to `ros-jazzy-...`
- [ ] System ROS is never sourced (`source /opt/ros/...` is forbidden)
- [ ] `pixi.lock` is never hand-edited

## Build

- [ ] C++ `ament_cmake` package builds and runs
- [ ] Python `ament_python` package builds and runs (with `setuptools<=58.2.0`)
- [ ] Custom interfaces (`msg`/`srv`/`action`) build; `ros2 interface show` works
- [ ] `package.xml` uses valid format-3 tags (no `<dependency>`)
- [ ] **macOS**: self-built C++ nodes link the env's libpython (else they abort
      with `_PyExc_*` flat-namespace error)

## Activation and clean shell

- [ ] After the first build, `[activation] scripts = ["install/setup.sh"]` wired
- [ ] `pixi run ros2 run <pkg> <node>` works from a clean shell (no manual source)
- [ ] A missing `install/setup.sh` only warns (does not hard-fail `pixi run`)

## Communication

- [ ] topic pub/sub, `ros2 topic echo`/`hz`
- [ ] service call, action send_goal, parameter get/set/list
- [ ] launch files run
- [ ] **macOS**: comms uses CycloneDDS (default Fast DDS fails for IPC on macOS)
- [ ] RMW switch resets the daemon (`ros2 daemon stop`); Zenoh starts its router
- [ ] QoS mismatch (reliable vs best_effort, transient_local late-joiner) diagnosed
- [ ] `ROS_DOMAIN_ID`: same id communicates, different ids are isolated

## GUI / headless

- [ ] `turtlesim` / `rviz2` launch where a display exists
- [ ] Headless/CI skips GUI with a recorded reason (`--help`, `xvfb-run` on Linux)

## Reproducibility and hygiene

- [ ] Fresh clone → `pixi install --locked` → `pixi run build` → run/test
- [ ] A change touches only expected files (`git diff` on manifest/lock/source)
- [ ] No "fixed it in the README" without actually fixing the environment

## Maintenance re-verification triggers

Re-run the relevant rows above when:

- pixi releases a new minor (CLI flags, lockfile format, defaults — e.g. the
  `run-post-link-scripts` default, the v6→v7 lock format)
- RoboStack publishes a new ROS 2 distro or changes package availability
- a new platform is targeted (Linux/CI vs macOS behave differently)
