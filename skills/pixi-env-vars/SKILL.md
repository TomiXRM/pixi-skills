---
name: pixi-env-vars
description: >-
  Use to set or reason about environment variables in a pixi workspace —
  ROS_DOMAIN_ID, ROS_DISTRO, RMW_IMPLEMENTATION, ROS_AUTOMATIC_DISCOVERY_RANGE,
  IP/host addresses, PYTHONPATH, etc. Covers [activation.env] (static + variable
  expansion), activation scripts (dynamic/computed values), per-task `env`,
  per-platform/per-feature activation, and the precedence order. Triggers:
  "set ROS_DOMAIN_ID/ROS_DISTRO in pixi", "pixi activation env", "env var not
  taking effect / which env wins", "set an env var for every pixi run". For
  building/running ROS 2 use pixi-ros2; for Docker images use pixi-docker.
---

# Environment variables in pixi

Set variables so they apply to every `pixi run` / `pixi shell`. Pick the right
mechanism: **static value → `[activation.env]`**, **computed/dynamic value →
an activation script**, **one task only → that task's `env`**.

## Static workspace-wide values: `[activation.env]`

```toml
[activation.env]
ROS_DOMAIN_ID = "42"
RMW_IMPLEMENTATION = "rmw_cyclonedds_cpp"
ROS_AUTOMATIC_DISCOVERY_RANGE = "LOCALHOST"
PYTHONIOENCODING = "utf-8"
```

Values may reference other variables (expanded at activation; verified):

```toml
[activation.env]
LIB_PATH = "$CONDA_PREFIX/lib"     # pixi sets CONDA_PREFIX to the env
PARENT = "hello"
CHILD = "$PARENT-world"            # -> "hello-world"
```

## Dynamic / computed values: an activation script

A value you must compute at activation (host IP, hostname, a timestamp) cannot
be a static TOML string — put it in an activation script:

```toml
[activation]
scripts = ["env.sh"]          # runs on every `pixi run` / `pixi shell`
```

```bash
# env.sh  (verified: produced IP_ADDR=192.168.x.x at activation)
# Only put genuinely computed values here. Static values like
# ROS_DISTRO="jazzy" belong in [activation.env], not in a script.
export IP_ADDR="$(ipconfig getifaddr en0 2>/dev/null || hostname -I | awk '{print $1}')"
```

`[activation]` (scripts) and `[activation.env]` are separate tables in the same
`pixi.toml` and coexist; order does not matter.

## Per-task override: a task's `env`

```toml
[tasks.sim]
cmd = "ros2 run turtlesim turtlesim_node"
env = { ROS_DOMAIN_ID = "7" }      # only for this task
```

## Precedence (highest wins)

```text
task.env  >  [activation.env]  >  activation scripts  >  dependencies' activation
          >  variables already in your outside shell
```

Verified consequences:

- A task's `env` overrides `[activation.env]` (task `ROS_DOMAIN_ID=99` beats
  activation's `42`).
- `[activation.env]` overrides a value exported in your outer shell (outer
  `ROS_DOMAIN_ID=7` → inside `pixi run` it is still `42`).

## Built-in variables (set by pixi, not overridable from outside)

`CONDA_PREFIX`, `CONDA_DEFAULT_ENV`, `PIXI_PROJECT_ROOT`, `PIXI_PROJECT_NAME`,
`PIXI_PROJECT_MANIFEST`, `PIXI_PROJECT_VERSION`, `PIXI_ENVIRONMENT_NAME`,
`PIXI_ENVIRONMENT_PLATFORMS`, `PIXI_PROMPT`, `INIT_CWD` (in `pixi run`), and a
`bin`-prepended `PATH`. Setting these in your shell does not override them.
Full list + the pixi-behaviour vars (`PIXI_CACHE_DIR`, `PIXI_HOME`, …) are in
[references/priority-and-builtins.md](references/priority-and-builtins.md).

## Per-platform / per-feature

```toml
[target.unix.activation]
scripts = ["env.sh"]
[target.win.activation]
scripts = ["env.bat"]

[feature.prod.activation.env]
ROS_DOMAIN_ID = "0"               # only in the `prod` environment
```

## macOS caveat (DYLD_*)

`DYLD_INSERT_LIBRARIES` (and other `DYLD_*`) set via `[activation.env]` or a
script are **stripped by macOS SIP** when pixi launches a child, so they do not
reach your process. Normal vars (`ROS_DOMAIN_ID`, `RMW_IMPLEMENTATION`) are not
affected. See the pixi-ros2 skill for the macOS C++ libpython workaround that
this rules out.

## Docs

- Priority + built-ins:
  <https://pixi.prefix.dev/latest/reference/environment_variables/>
- Activation:
  <https://pixi.prefix.dev/latest/workspace/environment/#activation>
