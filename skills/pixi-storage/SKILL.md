---
name: pixi-storage
description: >-
  Use when disk/storage is tight and pixi may be the cause — to find which pixi
  environments and caches are consuming space and decide what to reclaim.
  Triggers: "running out of disk", "pixi taking too much space", "which .pixi
  env / rattler cache is huge", "clean up pixi". Installs dua-cli/diskonaut,
  measures the rattler cache and per-project .pixi envs, explains hardlink-vs-copy
  across volumes, then ASKS before deleting. Identify first; never delete the
  user's data without confirmation.
---

# Diagnose pixi storage pressure

Workflow: **identify what is big → report it → ASK the user what to reclaim →
only then clean.** Never delete a user's environment or cache on your own.

## 1. Install the disk tools

```bash
pixi global install dua-cli diskonaut     # exposes `dua` and `diskonaut`
```

If `dua` is "command not found", the pixi global bin dir is not on PATH — call
it directly: `~/.pixi/bin/dua` (and `~/.pixi/bin/diskonaut`).

## 2. Know where pixi puts data

- **Rattler package cache** — the shared download store, often the single
  biggest item. macOS: `~/Library/Caches/rattler`; or wherever `PIXI_CACHE_DIR`
  points. Inspect with `pixi info` ("Cache dir").
- **Per-project envs** — `<project>/.pixi/envs/<name>` (the solved environments).
- **Global tool envs** — `~/.pixi/envs/<tool>` (usually small).

**Hardlink vs copy (the usual surprise):** an env hardlinks its files from the
rattler cache *only when the env is on the same filesystem/volume as the cache*.
A project on a different volume (e.g. under `/tmp`, an external disk, or a
different APFS volume) gets **full copies**, so N such envs cost N× the size
instead of sharing. This is the most common cause of runaway pixi disk use.

## 3. Measure (non-interactive)

```bash
DUA=~/.pixi/bin/dua
# 1) discover every project env on the machine (match the envs dir itself)
find ~ -type d -path "*/.pixi/envs" 2>/dev/null
# 2) headline: the cache, global pixi, and each project env found above
"$DUA" ~/Library/Caches/rattler ~/.pixi <project>/.pixi
# 3) per-item breakdown of a directory's children
"$DUA" <dir>/*
```

Note: `dua` sums apparent sizes. On macOS APFS, same-volume envs often share
blocks with the cache via clonefile (copy-on-write), so the real *unique* usage
can be less than the sum — treat same-volume numbers as an upper bound.

## 4. Drill down (interactive TUIs — for the user's own terminal)

`dua i <path>` and `diskonaut <path>` are full-screen interactive browsers. They
need a real TTY, so an automated/agent shell cannot drive them — tell the user to
run them directly:

```bash
dua i ~/Library/Caches/rattler     # navigate, mark, see live sizes
diskonaut ~                         # whole-tree treemap
```

## 5. Report, then ASK (do not auto-delete)

Summarize the biggest consumers (which env / cache, how big, and whether it is a
throwaway vs a real project). Then ask the user what to reclaim. Reclaim options,
all reversible/standard:

- **Package cache**: `pixi clean cache` — frees the rattler download cache; it is
  re-downloaded on the next `pixi install`. Safe but affects all projects.
- **A project's env**: `pixi clean` in the project, or `rm -rf <project>/.pixi`
  — recreatable with `pixi install` (the lockfile makes it reproducible).
- **Throwaway/temp workspaces**: delete the directory.
- **Cross-volume duplication**: move the project onto the cache's volume, or set
  `PIXI_CACHE_DIR` so the cache shares the env's volume (restores hardlinking).
- **Share one env across projects (optional prevention — offer, don't impose)**:
  you *can* register a single workspace globally and reference it from anywhere
  with `-w/--workspace`, so a big env (e.g. ROS 2) is not copied per project
  (`pixi workspace register -n <name>`, then `pixi run -w <name> ...`; verified).
  This changes the user's workflow, so mention it as an option and ask whether
  they want it — do not restructure their setup unprompted. See
  [references/reclaim-options.md](references/reclaim-options.md).

Only delete what the user confirms. Distinguish disposable test envs from real
projects before suggesting removal. See
[references/reclaim-options.md](references/reclaim-options.md).
