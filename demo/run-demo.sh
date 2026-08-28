#!/usr/bin/env bash
# Phase D: dispatch the 10 translators. Run this with an audience watching.
# The reviewer is dispatched separately by demo/run-reviewer.sh once German lands.
set -euo pipefail

echo "== scheduled work (the review bead should read BLOCKED) =="
gt scheduler list

echo
read -rp "press enter to dispatch 10 polecats... "

gt scheduler run --batch 10

echo
echo "== live polecats =="
gt agents

echo
echo "Watch progress with:  gt feed"
echo "Check the queue with: gt scheduler list"
echo "When the German bead closes, run: demo/run-reviewer.sh"
