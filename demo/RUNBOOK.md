# Droplet runbook

Everything below runs on the droplet (8 GB / 4 vCPU, Ubuntu 24.04). Gas Town,
`bd`, Dolt, tmux, and the Claude Code CLI are assumed installed, with the town
already created and healthy.

## 0. Pre-flight

```bash
gt doctor              # should be clean
swapon --show          # should be non-empty; see "Memory" below if it is not
```

**Memory.** Ten concurrent Claude sessions plus the four infra agents (Mayor,
Witness, Refinery, Deacon are each a real Claude process), Dolt, and the OS land
around 7.1 GB of 8 GB. DO droplets ship no swap by default, and overshoot means
the OOM killer takes out polecats mid-demo. If `swapon --show` is empty:

```bash
sudo fallocate -l 4G /swapfile && sudo chmod 600 /swapfile
sudo mkswap /swapfile && sudo swapon /swapfile
```

## 1. Configure

```bash
cd ~/gt
bash <(curl -fsSL https://raw.githubusercontent.com/a6do/gt-translation-demo/main/demo/configure-demo.sh)
```

Or clone first and run it locally:

```bash
cd ~/gt && git clone https://github.com/a6do/gt-translation-demo.git /tmp/demo
/tmp/demo/demo/configure-demo.sh
```

This adds the `gtdemo` rig, installs the `actors` namepool theme, registers the
`claude-haiku` runtime alias, and puts the scheduler into deferred dispatch with
a cap of 10.

Verify the names landed:

```bash
gt namepool themes actors     # 11 names, polecat-reviewer last
```

## 2. Create the work

```bash
cd ~/gt/gtdemo/mayor/rig
./demo/create-beads.sh
```

Creates 10 translation beads and 1 review bead blocked by the German one, groups
them in a convoy, and enqueues all 11. The scheduler is in deferred mode, so
nothing spawns yet.

The last line prints `gt scheduler list`. **The review bead must read BLOCKED.**
If it does not, the dependency did not take, and the demo's payoff will not work:

```bash
bd show <review-bead-id>      # confirm the blocked-by dependency
```

## 3. Run it

```bash
./demo/run-demo.sh
```

Pauses, then dispatches 10 polecats at once. Open a second pane for the live view:

```bash
gt feed
```

Talking points while it runs:

```bash
gt agents            # 10 polecats, each named after an actor
gt scheduler list    # 1 bead still BLOCKED while 10 work
gt convoy status     # progress
```

## 4. The dependency beat

Wait for the German bead to close (visible in `gt feed`, or `gt convoy status`).
Then:

```bash
./demo/run-reviewer.sh
```

`polecat-reviewer` spawns, reviews `README.de.md`, signs it, and merges.

Do not wait for the daemon to dispatch this on its own: its recovery heartbeat
defaults to 3 minutes.

## 5. Verify

```bash
cd ~/gt/gtdemo/mayor/rig && git pull
ls README.*.md                          # 10 translations
tail -1 README.de.md                    # "Reviewed by: polecat-reviewer"
git log --format='%an' | sort -u        # polecat identities as commit authors
gt convoy status                        # 11/11
```

## Timing

Roughly 6-10 minutes end to end, estimated rather than measured:

| Phase | Time |
|---|---|
| Spawn 10 polecats (2s stagger) | 20-30 s |
| Claude cold start + `gt prime` | 60-90 s (heaviest; 10 Node processes on 4 vCPU) |
| Translate, write, commit | 60-90 s |
| Refinery drains 10 MRs | 1-2 min |
| Reviewer: spawn, review, sign, merge | 1.5-2 min |

## Known risk: actor-to-language pairing

Names are allocated first-available in theme-file order (`NamePool.Allocate`).
Under deferred dispatch that allocation happens at dispatch time, so the pairing
depends on the order the dispatcher pulls pending beads, which is not confirmed
to be creation order.

This only affects which actor gets which language, never whether the demo works.
After the dry run, check the pairing:

```bash
gt agents
```

If it is off, either reorder `demo/actors.txt` to match the observed dispatch
order, or rename in place (this preserves the CV chain):

```bash
gt polecat identity rename gtdemo <old-name> <new-name>
```

## Reset between runs

```bash
gt polecat nuke gtdemo --all
gt namepool reset
cd ~/gt/gtdemo/mayor/rig && git reset --hard origin/main && rm -f README.*.md
```

**Do one full dry run before the live demo.** It validates the cold-start timing,
the actor pairing, and that 10 concurrent sessions actually hold in 8 GB.

## Mayor-driven run

The orchestration spec lives in [demo/TASK.md](TASK.md). Mail it to the Mayor,
attach, and tell it to go:

```bash
gt mail send mayor/ -s "Translation demo" \
  -m "Run the task in demo/TASK.md on rig gtdemo."
gt mayor attach
```

The scripts in this directory remain the deterministic fallback if the Mayor
mishandles the blocked-by dependency.
