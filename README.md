# Gas Town Translation Demo

A live demonstration of [Gas Town](https://github.com/gastownhall/gastown), a
multi-agent orchestration system, run as a translation workload.

This README is the subject of the demo. Ten agents translate it into ten
languages at the same time, and an eleventh agent reviews one of those
translations once it is finished. If you are reading a translated copy of this
file, an agent named after a famous actor wrote it.

## What the demo proves

Two things, in a single run.

**Parallel fan-out.** Ten workers are dispatched at once, each with its own git
worktree, its own branch, and its own isolated session. They do not coordinate
with each other. Their results are collected through a merge queue that
serializes the pushes without serializing the work.

**Dependent tasks.** The eleventh task cannot begin until a specific earlier
task has finished. It is not scheduled by a timer or by a human watching for
the right moment. The dependency is declared up front, and the scheduler holds
the task back until the blocker closes on its own.

The second point is the harder one, and it is the reason the demo exists.
Running many agents in parallel is not difficult. Making one agent reliably wait
for another, across separate processes that each forget everything when they
restart, is where most multi-agent systems fall apart.

## The cast

Each worker is a polecat: a Gas Town agent with a persistent identity and an
ephemeral session. Every polecat is named after a well known actor from its
target language.

| Language | Output file | Polecat |
|----------|-------------|---------|
| Mandarin Chinese | `README.zh.md` | `polecat-jackie-chan` |
| Hindi | `README.hi.md` | `polecat-shah-rukh-khan` |
| Spanish | `README.es.md` | `polecat-penelope-cruz` |
| French | `README.fr.md` | `polecat-jean-reno` |
| Arabic | `README.ar.md` | `polecat-omar-sharif` |
| Bengali | `README.bn.md` | `polecat-soumitra-chatterjee` |
| Portuguese | `README.pt.md` | `polecat-rodrigo-santoro` |
| Russian | `README.ru.md` | `polecat-yul-brynner` |
| Urdu | `README.ur.md` | `polecat-fawad-khan` |
| German | `README.de.md` | `polecat-bruno-ganz` |

The eleventh polecat is `polecat-reviewer`. It waits for `polecat-bruno-ganz` to
finish, then checks the German translation against this original, corrects
anything wrong, and signs the file.

The languages are the ten most widely spoken in the world, excluding English,
which is the source. German is included in place of Indonesian so that the
review step lands on a language most demo audiences can spot-check themselves.

## How it works

Work is tracked as beads, the issue records Gas Town uses as its control plane.
Eleven beads are created: ten translations and one review. The review bead
declares a blocked-by dependency on the German bead.

The dispatch scheduler runs in deferred mode with a concurrency cap of ten. In
this mode it filters pending work through a readiness check before dispatching,
so a bead with an unresolved blocker is never handed to a worker. The review
bead sits in the queue, visibly blocked, while the ten translators run.

When the German translation merges, its bead closes. The review bead becomes
ready on the next dispatch pass, and `polecat-reviewer` spawns to pick it up.

Each polecat commits under its own identity, so the git history records which
agent produced which file.

## Running it

The demo runs on a small Linux host with Gas Town, Beads, Dolt, tmux, and the
Claude Code CLI already installed.

```bash
demo/configure-demo.sh    # rig, polecat names, scheduler
demo/create-beads.sh      # eleven beads and the dependency
demo/run-demo.sh          # dispatch the ten translators
demo/run-reviewer.sh      # dispatch the dependent review task
```

See [demo/RUNBOOK.md](demo/RUNBOOK.md) for the full operator guide, including
pre-flight checks, memory sizing, verification steps, and how to reset between
runs.

A complete run takes roughly six to ten minutes.

## Repository contents

| Path | Purpose |
|------|---------|
| `README.md` | This file. The translation source. |
| `demo/actors.txt` | Polecat name pool, in allocation order. |
| `demo/languages.txt` | Language, output filename, and polecat for each task. |
| `demo/configure-demo.sh` | Rig setup, name pool, runtime alias, scheduler config. |
| `demo/create-beads.sh` | Creates the eleven beads and wires the dependency. |
| `demo/run-demo.sh` | Dispatches the ten translators. |
| `demo/run-reviewer.sh` | Dispatches the review task once German has landed. |
| `demo/RUNBOOK.md` | Operator guide for the live run. |
