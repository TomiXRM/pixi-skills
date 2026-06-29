# ROS 2 + colcon image with pixi

A ROS 2 CI/CD image: install the locked RoboStack env, build the colcon
workspace, and ship a minimal runtime whose entrypoint activates the pixi env
**and** overlays the built workspace, so `ros2 run <your_pkg> ...` works.

## pixi.toml

```toml
[workspace]
name = "ros2docker"
version = "0.1.0"
channels = ["robostack-jazzy", "conda-forge"]
# include the Linux platform(s) the image builds for (amd64 / arm64)
platforms = ["linux-64", "linux-aarch64", "osx-arm64"]

[tasks]
build = "colcon build --symlink-install"

[dependencies]
# ros-base, not desktop: no GUI in CI -> much smaller image
ros-jazzy-ros-base = "*"
ros-jazzy-demo-nodes-cpp = "*"
colcon-common-extensions = "*"
setuptools = "<=58.2.0"
```

Re-lock after editing platforms/deps: `pixi lock` (and commit `pixi.lock`).

## Dockerfile

```dockerfile
# syntax=docker/dockerfile:1
# --- build stage: install locked ROS 2 env + build the colcon workspace ---
FROM ghcr.io/prefix-dev/pixi:0.71.2 AS build
WORKDIR /app
COPY pixi.toml pixi.lock ./
RUN pixi install --locked
COPY src ./src
# plain colcon build (NOT --symlink-install) so install/ is self-contained
RUN pixi run colcon build
# entrypoint: activate the pixi env, overlay the built workspace, then exec
RUN pixi shell-hook -s bash > /entry.sh \
 && echo 'source /app/install/setup.sh' >> /entry.sh \
 && echo 'exec "$@"' >> /entry.sh

# --- runtime stage: minimal image, no pixi ---
FROM ubuntu:24.04 AS runtime
WORKDIR /app
COPY --from=build /app/.pixi/envs/default /app/.pixi/envs/default
COPY --from=build /app/install /app/install
COPY --from=build /entry.sh /entry.sh
ENTRYPOINT ["/bin/bash", "/entry.sh"]
CMD ["ros2", "pkg", "list"]
```

`.dockerignore`:

```text
.pixi/
.git/
build/
install/
log/
__pycache__/
```

## Run

```bash
docker build -t my-ros2:latest .
docker run --rm my-ros2:latest                                   # ros2 pkg list
docker run --rm my-ros2:latest ros2 run demo_nodes_cpp talker    # prebuilt node
docker run --rm my-ros2:latest ros2 run py_demo py_talker        # your built node
```

## Key points

- **Inside the container the env path is fixed** (`/app/.pixi/envs/default`);
  copy it to the same path so `shell-hook` activation resolves.
- **Workspace overlay**: `colcon build` is run in the build stage; the entrypoint
  sources `install/setup.sh` after the pixi activation, exactly like the
  `[activation] scripts` mechanism in a local dev workspace. Use plain
  `colcon build` (not `--symlink-install`) so `install/` has no symlinks into
  `build/`.
- **RMW on Linux**: the default Fast DDS works in Linux containers — the macOS
  CycloneDDS workaround is NOT needed here. (If you run multiple containers that
  must talk, set a shared `ROS_DOMAIN_ID` and the right network mode.)
- **No macOS C++ fix**: the libpython link block needed on macOS is not needed
  in a Linux image.
- **Size**: prefer `ros-jazzy-ros-base` + the specific packages you need over
  `ros-jazzy-desktop` for CI.

See [ci-and-caching.md](ci-and-caching.md) for amd64/arm64, `--locked`, BuildKit
cache mounts, and a GitHub Actions workflow.
