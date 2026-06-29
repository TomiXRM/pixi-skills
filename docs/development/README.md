# Development provenance

These are the working notes and validation logs behind the skills — kept for
transparency and to help future maintenance. They are not required reading to
*use* the skills (start at the repo [README](../../README.md) and
[AGENTS.md](../../AGENTS.md)).

## Contents

- [notes/](notes/) — design decisions and on-machine investigation notes
  (environment facts, the macOS C++ fix, macOS DDS, search, Docker, env vars,
  storage). Distilled for users into [../verified-facts.md](../verified-facts.md).
- [feedback-loop/](feedback-loop/) — the empirical validation rounds: fresh
  sub-agents ran each skill, and the defects they surfaced were fixed.

## A note on "SPEC"

Several notes mention an internal **SPEC** — a private benchmark of failure modes
a pixi + ROS 2 skill must handle. That document is intentionally not published.
Its public, distilled form is [../checklist.md](../checklist.md); use that as the
acceptance bar.
