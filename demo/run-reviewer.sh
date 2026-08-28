#!/usr/bin/env bash
# Phase D, second beat: dispatch the dependent review task.
#
# Do not wait for the daemon to do this on its own. Its recovery heartbeat
# defaults to 3 minutes, which is three minutes of dead air on exactly the
# moment the demo exists to show.
set -euo pipefail

echo "== the review bead should now be unblocked =="
gt scheduler list

echo
read -rp "press enter to dispatch polecat-reviewer... "

gt scheduler run --batch 1

gt agents
