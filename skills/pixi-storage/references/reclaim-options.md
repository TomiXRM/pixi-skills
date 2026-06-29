# Reclaiming pixi disk space (options + safety)

Always identify and confirm with the user before deleting. The options below are
ordered low-risk → higher-impact.

## `pixi clean cache`

Clears the rattler package download cache (`PIXI_CACHE_DIR` /
`~/Library/Caches/rattler`). Reversible: packages are re-downloaded on the next
`pixi install`. Affects every project that shares the cache, so the next install
anywhere is slower (network). Safe to run; just not free on next use.

```bash
pixi clean cache            # all of it
```

## Remove a project's environment

The solved env is regenerable from `pixi.toml` + `pixi.lock`, so removing it is
reversible:

```bash
# inside the project
pixi clean                  # removes the project's .pixi env(s)
# or
rm -rf <project>/.pixi      # same effect
pixi install                # recreate when needed (uses the lock)
```

## Delete throwaway / temporary workspaces

Scratch or test workspaces (e.g. under `/tmp` or a scratch dir) are usually
disposable — delete the whole directory. Confirm it is not a real project first
(no uncommitted source, not the user's working repo).

## Fix cross-volume duplication (root cause)

If projects live on a different volume than the cache, each env is a full copy.
Restore hardlink sharing by either:

- moving the project onto the cache's volume, or
- pointing the cache at the env's volume:

```bash
export PIXI_CACHE_DIR=/path/on/same/volume/as/projects
```

## Share ONE environment across projects (registered workspace)

Optional — present it as a possibility and ask; this is not mandatory and it
changes how the user runs things, so never restructure their projects unprompted.

The idea: instead of every project building its own copy of a huge env (e.g.
ROS 2), register one workspace globally and reference it from anywhere with
`-w/--workspace`. Verified in pixi 0.71.2:

```bash
# in the workspace that owns the big env:
pixi workspace register -n ros2ws            # register (default name = workspace name)
pixi workspace register list                 # -> ros2ws = "/path/to/ros2ws"

# from ANY other directory (no local pixi.toml needed):
pixi run   -w ros2ws ros2 pkg list
pixi shell -w ros2ws
pixi add   -w ros2ws ros-jazzy-rviz2         # add/install also take -w
pixi workspace register remove ros2ws        # deregister; `prune` drops stale entries
```

The env's bytes live in one place, so N projects no longer cost N× the env.
Best paired with keeping that workspace on the same volume as the rattler cache.

## What NOT to do

- Do not hand-delete files inside `.pixi/envs/...` piecemeal — remove the whole
  env dir and let `pixi install` rebuild it.
- Do not delete a user's real project env or the shared cache without asking,
  even when tight on space; identify and confirm first.
- Do not delete `pixi.lock` to "save space" — it is tiny and essential for
  reproducibility.
