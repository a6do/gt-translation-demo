#!/usr/bin/env bash
# Live progress view for the translation demo.
#
# Built on git and tmux rather than 'gt convoy list', which currently
# under-reports polecats. Git shows what actually landed; tmux shows what is
# actually running. Neither can lie about it.
set -uo pipefail

RIG=${RIG:-gtdemo}
REPO_DIR=${REPO_DIR:-$HOME/gt/$RIG/mayor/rig}
INTERVAL=${INTERVAL:-3}
EXPECTED=${EXPECTED:-10}

while true; do
  clear
  echo "GAS TOWN TRANSLATION DEMO            $(date +%H:%M:%S)"
  echo "======================================================"

  if ! cd "$REPO_DIR" 2>/dev/null; then
    echo
    echo "  no repo at $REPO_DIR"
    echo "  set REPO_DIR=... if the rig lives elsewhere"
    sleep "$INTERVAL"
    continue
  fi

  git fetch -q origin main 2>/dev/null

  files=$(git ls-tree --name-only origin/main 2>/dev/null | grep -E '^README\.[a-z]{2}\.md$' || true)
  landed=$(printf '%s\n' "$files" | grep -c . || true)

  echo
  echo "TRANSLATIONS LANDED          $landed of $EXPECTED"
  if [ -n "$files" ]; then
    printf '%s\n' "$files" | sed 's/^/  /'
  else
    echo "  none yet"
  fi

  echo
  echo "LIVE SESSIONS"
  sessions=$(tmux ls 2>/dev/null | grep -E '^gt-' | sed 's/:.*//' || true)
  if [ -n "$sessions" ]; then
    printf '%s\n' "$sessions" | sed 's/^/  /'
  else
    echo "  none"
  fi

  echo
  echo "RECENT COMMITS"
  git log origin/main --format='  %an  %s' -8 2>/dev/null || echo "  none"

  echo
  echo -n "GERMAN REVIEW                "
  if git show origin/main:README.de.md 2>/dev/null | tail -1 | grep -q "Reviewed by"; then
    echo "signed by polecat-reviewer"
  elif printf '%s\n' "$files" | grep -q '^README\.de\.md$'; then
    echo "translated, awaiting review"
  else
    echo "pending"
  fi

  sleep "$INTERVAL"
done
