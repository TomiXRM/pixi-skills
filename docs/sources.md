# Information sources to check periodically

The skills encode behaviour that depends on pixi, RoboStack, and ROS 2. When any
of these change, re-verify the affected skill against [checklist.md](checklist.md).
Each source lists **what to watch** — the kind of change that would break a skill.

[TOC]

## pixi (the package manager)

- [pixi releases](https://github.com/prefix-dev/pixi/releases) — **watch:** new
  CLI flags/defaults, lockfile format bumps (e.g. v6→v7), behaviour changes (e.g.
  `run-post-link-scripts` default). Pin the version the skills assume.
- [CLI reference — `pixi add`](https://pixi.prefix.dev/latest/reference/cli/pixi/add/)
  — **watch:** new dependency forms (git/pypi/url), flag renames.
- [Manifest reference](https://pixi.prefix.dev/latest/reference/pixi_manifest/)
  — **watch:** `[activation]`, `[activation.env]`, `[target.*]`, `[feature.*]`,
  environments.
- [Environment variables](https://pixi.prefix.dev/latest/reference/environment_variables/)
  — **watch:** the precedence order and built-in `PIXI_*` vars.
- [Activation](https://pixi.prefix.dev/latest/workspace/environment/#activation)
  — **watch:** activation env/scripts semantics, variable expansion.
- [Container deployment](https://pixi.prefix.dev/latest/deployment/container/)
  — **watch:** the recommended multi-stage + `shell-hook` pattern, base image
  tags (`ghcr.io/prefix-dev/pixi`).
- [ROS 2 tutorial](https://pixi.prefix.dev/latest/tutorials/ros2/) — **watch:**
  the canonical channel order and `setuptools` pin.

## RoboStack (ROS 2 as conda packages)

- [Getting started](https://robostack.github.io/GettingStarted.html) — **watch:**
  channel names (`robostack-jazzy`), the "don't source system ROS" guidance.
- [Jazzy package availability matrix][jazzy] — **watch:** which packages exist
  per platform (macOS has fewer than Linux), exact names, version bumps.
  Raw for scripts: `https://raw.githubusercontent.com/RoboStack/robostack.github.io/master/docs/jazzy.md`
- [RoboStack repo](https://github.com/RoboStack/robostack) — **watch:** new ROS 2
  distros (swap `jazzy`→`kilted`/…), build issues.

[jazzy]: https://github.com/RoboStack/robostack.github.io/blob/master/docs/jazzy.md

## ROS 2 (Jazzy)

- [Jazzy docs / tutorials](https://docs.ros.org/en/jazzy/) — **watch:** CLI
  changes (topic/service/action/param/launch/bag).
- [RMW implementations](https://docs.ros.org/en/jazzy/Installation/RMW-Implementations.html)
  — **watch:** default RMW, available implementations.
- [QoS settings](https://docs.ros.org/en/jazzy/Concepts/Intermediate/About-Quality-of-Service-Settings.html)
  — **watch:** default QoS, compatibility rules.
- [rmw_zenoh](https://github.com/ros2/rmw_zenoh) — **watch:** router workflow,
  daemon caveats.

## CI / Docker

- [prefix-dev/setup-pixi](https://github.com/prefix-dev/setup-pixi) — **watch:**
  the GitHub Action inputs (`locked`, caching).
- [pavelzw/pixi-docker-example](https://github.com/pavelzw/pixi-docker-example)
  — reference Dockerfiles.

## Community / practical (denkiwakame)

User-provided, practitioner-focused; good for real-world gotchas. Notion pages
are JS-rendered, so a browser (not a plain fetch) is needed to read them.

- pixi + ROS 2 / reproducible environments — speakerdeck (linked from the
  internal spec).
- pixi + Docker — `https://denkiwakame.notion.site/pixi-docker-2c73175c6b6a8099b5c1ec0761f9ac69`
- Pixi FAQ — `https://denkiwakame.notion.site/Pixi-FAQ-3053175c6b6a80ebbaa2f62a2f082bee`
  (**not yet folded in** — pending a readable copy).
- prefix.dev on X — feature announcements (e.g. the global workspace registry
  `pixi workspace register` + `-w/--workspace`).

## How to use this list

1. Skim releases/changelogs for the sources above.
2. For anything that changed, re-run the matching rows of
   [checklist.md](checklist.md) on a real machine.
3. Update the skill + [verified-facts.md](verified-facts.md); keep machine-
   dependent numbers out (see [OKF.md](OKF.md)).
