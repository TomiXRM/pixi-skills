# CI/CD and caching for pixi Docker builds

## Reproducibility

- Always `pixi install --locked` in the build stage. It fails if `pixi.lock` is
  stale relative to `pixi.toml`, which is exactly what you want in CI — the image
  is built from the committed lock, not a fresh solve.
- Commit both `pixi.toml` and `pixi.lock`. Never hand-edit the lock.
- `--frozen` is the stricter cousin: install strictly from the lock without even
  checking it against the manifest (fastest, assumes lock is correct).

## Platforms (important on Apple Silicon)

- The lock must contain the platform the container builds for, or `--locked`
  fails. Add the platforms you build to `pixi.toml` and re-lock:

```toml
[workspace]
platforms = ["linux-64", "linux-aarch64", "osx-arm64"]
```

- `docker build` on Apple Silicon defaults to `linux/arm64` → needs
  `linux-aarch64` in the lock. CI runners are usually amd64 → need `linux-64`.
- Pin the build target explicitly for CI: `docker build --platform linux/amd64 .`
  (build multi-arch with `docker buildx build --platform linux/amd64,linux/arm64`).

## Layer caching

- Copy only `pixi.toml` + `pixi.lock` before `pixi install`, then copy the rest
  of the source afterwards. Editing source then does not bust the (slow)
  dependency layer.
- BuildKit cache mount for the rattler package cache speeds repeated builds:

```dockerfile
RUN --mount=type=cache,target=/root/.cache/rattler pixi install --locked
```

- In GitHub Actions, enable BuildKit cache export/import
  (`cache-from`/`cache-to: type=gha`) on the build step.

## GitHub Actions example

```yaml
name: build-image
on: [push]
jobs:
  docker:
    runs-on: ubuntu-latest          # amd64 -> lock needs linux-64
    steps:
      - uses: actions/checkout@v4
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          platforms: linux/amd64
          push: false
          tags: my-ros2-app:ci
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

For running tests during CI without building an image, you can also just use
pixi directly on the runner:

```yaml
      - uses: prefix-dev/setup-pixi@v0
        with: { locked: true }
      - run: pixi run test
```
