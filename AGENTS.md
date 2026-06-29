# AGENTS.md — maintaining pixi-skills

Guidance for an AI agent (or human) maintaining this repository. `CLAUDE.md` is a
symlink to this file.

[TOC]

## What this repo is

Five self-contained Claude Code skills for using pixi with ROS 2, Docker/CI,
environment variables, and disk hygiene. Each skill is a directory under
`skills/` with a `SKILL.md` (YAML frontmatter `name` + `description`, then the
body) and a `references/` folder (and `scripts/` where useful).

## Layout

```text
skills/<name>/SKILL.md          # entry point; routing description + self-contained body
skills/<name>/references/        # depth: full examples, matrices, edge cases
docs/checklist.md                # behaviour-level acceptance bar (re-verify against this)
docs/sources.md                  # upstream sources to watch + what can break
docs/verified-facts.md           # the verified gotchas the skills rely on
docs/OKF.md                      # the Markdown style for all docs
docs/development/                # validation logs + design notes (provenance)
```

## Non-negotiable principles

1. **Verify on a real machine before writing it into a skill.** Every command in
   a `SKILL.md`/reference must have been run. Failures found this way become
   documented fixes, not omissions (that is how the macOS `_PyExc` crash and
   Fast-DDS-on-macOS facts got in).
2. **Validate clarity with a fresh sub-agent.** A skill is "done" only after a
   blank executor (e.g. a Sonnet sub-agent) follows the `SKILL.md` and produces
   the artifact without getting stuck. Use the `empirical-prompt-tuning` method:
   inline the skill body, give a realistic scenario + a requirement checklist
   (≥1 `[critical]`), evaluate both the executor's self-report and side metrics
   (`tool_uses`, retries, pass/fail), apply the smallest fix, repeat until two
   consecutive clean rounds. Logs of past rounds are in `docs/development/`.
3. **Markdown follows [OKF](docs/OKF.md).** Single H1, ATX headings, fenced code
   with language, ~80-col source, `[TOC]` for long docs.
4. **Never record machine-dependent values** (timings, throughput, `duration_ms`)
   as facts — they vary by machine. Prefer qualitative statements and behavioural
   metrics. (`docs/development/no-machine-dependent-values` rationale.)
5. **Safety behaviours stay in the skills.** `pixi-storage`: identify → ask →
   only then clean; never delete a user's data unprompted. Workflow changes (e.g.
   sharing one env via `pixi workspace register`) are offered as options and the
   user is asked — never imposed.

## Authoring a SKILL.md

- The **description** is the routing layer — make it specific (trigger phrases +
  what it is NOT for) so the right skill fires and the five do not collide.
- Keep the **common path self-contained in `SKILL.md`**; push verbose examples to
  `references/`. If following the skill forces constant reference-descent, the
  body is too thin (watch for `tool_uses` spikes in validation).
- Cross-link sibling skills (e.g. pixi-ros2 ↔ pixi-ros2-search ↔ pixi-docker)
  instead of duplicating.

## Update workflow (when upstreams move)

1. Skim the sources in [docs/sources.md](docs/sources.md) for changes.
2. For anything changed, re-run the matching rows of
   [docs/checklist.md](docs/checklist.md) on a real machine.
3. Update the affected `SKILL.md`/reference and
   [docs/verified-facts.md](docs/verified-facts.md).
4. Re-validate the changed skill with a fresh sub-agent (principle 2).
5. Reinstall to test: `cp -R skills/<name> ~/.claude/skills/<name>`.

## Platform note

Verified on macOS / Apple Silicon (`osx-arm64`). Linux and CI differ in real
ways (Fast DDS works on Linux; the macOS C++ libpython link and CycloneDDS
requirement do not apply). Always state the platform a claim was verified on and
call out divergence inside the skill.

## Adding a new skill

Create `skills/<name>/SKILL.md` (+ `references/`), verify on-machine, validate
with a sub-agent, add a row to `README.md`, list watch-sources in
`docs/sources.md`, and record any new gotchas in `docs/verified-facts.md`.
