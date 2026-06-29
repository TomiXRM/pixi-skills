# `pixi add` reference (full surface)

Every supported form of `pixi add`, with the manifest section each writes to and
when to reach for it. The conda/scope/pypi forms below were verified on this
machine; the git-source forms are from the official `pixi add` docs (they need
network and, for conda git sources, pixi-build). Full docs:
<https://pixi.prefix.dev/latest/reference/cli/pixi/add/>.

## Conda dependencies → `[dependencies]`

```bash
pixi add numpy                         # latest compatible
pixi add numpy pandas "pytorch>=1.8"   # several at once, mixed specs
pixi add "numpy>=1.22,<1.24"           # version range (quote it)
```

For ROS: `pixi add ros-jazzy-<pkg>`; pin build tools like
`pixi add "setuptools<=58.2.0"` (needed for ament_python).

## Scope / target flags

| Flag | Writes to | Use for |
| --- | --- | --- |
| `--platform osx-64` | `[target.osx-64.dependencies]` | a dep only on one platform |
| `--build` | `[build-dependencies]` | build-time tools (e.g. `cmake`) |
| `--host` | `[host-dependencies]` | host deps (e.g. `"python>=3.9.0"`) |
| `--feature featurex` | `[feature.featurex.dependencies]` | deps for a pixi *environment*/feature (e.g. a `prod` or `lint` env) |
| `--pypi` | `[pypi-dependencies]` | PyPI packages (see below) |

```bash
pixi add --platform osx-64 clang
pixi add --build cmake
pixi add --host "python>=3.9.0"
pixi add --feature featurex numpy
```

`--feature` is how you build separate environments — e.g. a trimmed `prod`
environment for a Docker image (`pixi install -e prod`, see the pixi-docker
skill).

## Behaviour flags

```bash
pixi add --manifest-path ~/myworkspace/pixi.toml numpy   # target another manifest
pixi add --no-install numpy           # update manifest+lock, skip installing now
pixi add --no-lockfile-update numpy   # update manifest only, don't touch the lock
```

`--no-install` is handy for editing a manifest for *another* platform (e.g.
adding a Linux-only dep from a Mac) without solving the local env.

## Conda git sources (needs pixi-build)

```bash
pixi add --git https://github.com/wolfv/pixi-build-examples boost-check
pixi add --git https://github.com/wolfv/pixi-build-examples --branch main --subdir boost-check boost-check
pixi add --git https://github.com/wolfv/pixi-build-examples --tag v0.1.0 boost-check
pixi add --git https://github.com/wolfv/pixi-build-examples --rev e50d4a1 boost-check
```

## PyPI dependencies → `[pypi-dependencies]`

```bash
pixi add --pypi requests[security]                 # extras
pixi add --pypi Django==5.1rc1                      # exact (incl. pre-release)
pixi add --pypi "boltons>=24.0.0" --feature lint    # into a feature/env
# direct URL / wheel:
pixi add --pypi "boltons @ https://files.pythonhosted.org/packages/.../boltons-24.0.0-py3-none-any.whl"
# git / local path / editable:
pixi add --pypi "exchangelib @ git+https://github.com/ecederstrand/exchangelib"
pixi add --pypi "project @ file:///absolute/path/to/project"
pixi add --pypi "project@file:///absolute/path/to/project" --editable
```

## PyPI from a git repo (`--git ... --pypi`)

```bash
pixi add --git https://github.com/mahmoud/boltons.git boltons --pypi
pixi add --git https://github.com/mahmoud/boltons.git boltons --branch main --pypi
pixi add --git https://github.com/mahmoud/boltons.git boltons --rev e50d4a1 --pypi
pixi add --git https://github.com/mahmoud/boltons.git boltons --tag v0.1.0 --pypi
pixi add --git https://github.com/mahmoud/boltons.git boltons --tag v0.1.0 --pypi --subdir boltons
```

## Rules of thumb for this project

- Prefer conda (`pixi add <name>`) when the package exists on conda-forge /
  RoboStack; fall back to `--pypi` for PyPI-only libs. Never `pip install`.
- Quote any spec containing `>`, `<`, `[`, or spaces.
- `pixi add` always updates `pixi.lock` (unless `--no-lockfile-update`); never
  hand-edit the lock.
- To find the exact conda name first, use the pixi-ros2-search skill.
