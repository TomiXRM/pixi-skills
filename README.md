# pixi-skills

Agent skills for using the [pixi](https://pixi.sh) package manager with ROS 2
(RoboStack), Docker/CI-CD, environment variables, and disk hygiene. Each skill is
a self-contained Claude Code skill (`SKILL.md` + `references/`) whose claims were
verified on a real machine and validated with fresh sub-agents.

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

[TOC]

## Skills

| Skill | Use it for |
| --- | --- |
| [pixi-ros2](skills/pixi-ros2/SKILL.md) | Set up, build, and run ROS 2 (Jazzy) via pixi + RoboStack; avoid the rosdep/apt/pip traps; macOS specifics |
| [pixi-ros2-search](skills/pixi-ros2-search/SKILL.md) | Discover which ROS 2 packages are pixi-installable, exact conda names, per-platform availability |
| [pixi-docker](skills/pixi-docker/SKILL.md) | Containerize a pixi project (incl. ROS 2) for CI/CD with a minimal, locked image |
| [pixi-env-vars](skills/pixi-env-vars/SKILL.md) | Manage env vars (ROS_DOMAIN_ID, ROS_DISTRO, IP, …) via activation env/scripts and precedence |
| [pixi-storage](skills/pixi-storage/SKILL.md) | Diagnose disk pressure from pixi and decide what to reclaim (identify → ask → clean) |

## Install

These are Claude Code skills. Install by copying (or symlinking) a skill
directory into your skills folder:

```bash
# all of them
cp -R skills/* ~/.claude/skills/
# or symlink one for live editing
ln -s "$PWD/skills/pixi-ros2" ~/.claude/skills/pixi-ros2
```

Claude Code discovers each skill from its `SKILL.md` frontmatter.

## Scope and verification

- Verified on macOS / Apple Silicon (`osx-arm64`) with pixi 0.71.x and ROS 2
  Jazzy via RoboStack. Linux/CI differences are called out inside the skills.
- Every command in a skill was run on a real machine; failures found this way
  (e.g. the macOS C++ `_PyExc` crash, Fast DDS not working on macOS) are encoded
  as fixes, not omitted.
- Machine-dependent numbers (timings, throughput) are intentionally **not**
  recorded — they vary by machine. See [docs/OKF.md](docs/OKF.md).

## Maintenance

This repo is meant to be kept current as pixi / ROS 2 / RoboStack evolve.

- [AGENTS.md](AGENTS.md) — how to maintain and re-verify the skills (read this
  first; `CLAUDE.md` is a symlink to it).
- [docs/sources.md](docs/sources.md) — information sources to check periodically.
- [docs/verified-facts.md](docs/verified-facts.md) — the verified gotchas the
  skills depend on.
- [docs/checklist.md](docs/checklist.md) — the behaviour-level acceptance bar to
  re-verify after a pixi/ROS 2/RoboStack update.
- [docs/OKF.md](docs/OKF.md) — the Markdown style all docs follow.
- [docs/development/](docs/development/) — validation logs and design notes
  behind the skills.

## License

[Apache License 2.0](LICENSE). © 2026 TomiXRM.
