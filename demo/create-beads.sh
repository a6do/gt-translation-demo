#!/usr/bin/env bash
# Phase C: create the 10 translation beads plus the dependent review bead,
# wire the dependency, group them in a convoy, and enqueue them all.
set -euo pipefail

RIG=${RIG:-gtdemo}
DEMO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
IDS=()
GERMAN_ID=""

echo "== creating translation beads =="
while IFS='|' read -r code language _actor; do
  [[ -z "$code" || "$code" == \#* ]] && continue

  id=$(bd create "Translate README into $language" \
    -t task --silent -d "Translate README.md into $language.

Write the result to README.$code.md in the repository root.

Rules:
- Preserve all markdown structure: headings, tables, lists, links.
- Do not translate fenced code blocks, inline code, commands, flags, or identifiers.
- Translate the prose around them, including table cell descriptions.
- Keep the same section order as the English original.

When the file is written, commit it and run 'gt done'.")

  echo "  $id  $language -> README.$code.md"
  IDS+=("$id")
  [[ "$code" == "de" ]] && GERMAN_ID="$id"
done < "$DEMO_DIR/languages.txt"

if [[ -z "$GERMAN_ID" ]]; then
  echo "error: no German bead created, cannot wire the review dependency" >&2
  exit 1
fi

echo "== creating the review bead, blocked by $GERMAN_ID =="
REVIEW_ID=$(bd create "Review the German translation" \
  -t task --silent --deps "blocked-by:$GERMAN_ID" -d "Review README.de.md against the English README.md.

Check for accuracy, natural tone, complete coverage of every section, and that
no code, commands, or identifiers were translated. Fix anything wrong.

Then append exactly this line to the end of README.de.md:

Reviewed by: polecat-reviewer

Commit the result and run 'gt done'.")

echo "  $REVIEW_ID  review (blocked by $GERMAN_ID)"

echo "== creating the convoy =="
gt convoy create "README in 10 languages" "${IDS[@]}" "$REVIEW_ID"

echo "== enqueueing work =="
# The scheduler is in deferred mode, so these enqueue rather than spawn.
# Sling order matches actors.txt order to line the actors up with their languages.
for id in "${IDS[@]}"; do
  gt sling "$id" "$RIG" --agent claude-haiku
done
gt sling "$REVIEW_ID" "$RIG"   # reviewer keeps the default runtime

echo
echo "German bead: $GERMAN_ID"
echo "Review bead: $REVIEW_ID"
echo "$REVIEW_ID" > "$DEMO_DIR/.review-bead-id"
echo
gt scheduler list
