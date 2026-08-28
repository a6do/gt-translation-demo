#!/usr/bin/env bash
# Phase B: configure the rig, the polecat namepool, and the dispatch scheduler.
# Run once on the droplet. Idempotent enough to re-run after a nuke.
set -euo pipefail

RIG=${RIG:-gtdemo}
REPO=${REPO:-https://github.com/a6do/gt-translation-demo.git}
DEMO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

echo "== adding rig $RIG =="
gt rig add "$RIG" "$REPO" || echo "rig already exists, continuing"

echo "== registering the actor namepool =="
# The namepool theme IS the naming mechanism. Targeting a polecat by name with
# 'gt sling <bead> <rig>/<name> --create' does NOT honor the name: sling_target.go
# spawns a fresh pool-named polecat instead.
gt namepool create actors --from-file "$DEMO_DIR/actors.txt" || echo "theme exists, continuing"
gt namepool set actors

echo "== registering the haiku runtime alias =="
gt config agent set claude-haiku "claude --model haiku --dangerously-skip-permissions"

echo "== configuring deferred dispatch =="
# max_polecats > 0 switches the scheduler into deferred dispatch, which is what
# activates the BlockerAware readiness filter. That filter is what holds the
# review bead back until the German bead closes.
gt config set scheduler.max_polecats 10
gt config set scheduler.batch_size 10    # default is 1 per tick, which would serialize everything
gt config set scheduler.spawn_delay 2s   # stagger the Dolt writes during the spawn burst

echo
echo "Configured. Namepool:"
gt namepool themes actors
