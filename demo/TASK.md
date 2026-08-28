# Translation task

Orchestration spec for the Mayor. Rig: `gtdemo`.

## Goal

Translate this repository's `README.md` into 10 languages in parallel, then have
an eleventh worker review one of those translations. The review must not begin
until the translation it reviews has landed. That dependency is the point of the
exercise.

## Step 1 - Create the translation beads

`demo/languages.txt` has one line per language:

```
code|language|polecat-name
```

Create one task bead per line. Each description must tell the worker to:

- Translate `README.md` into that language.
- Write the result to `README.<code>.md` in the repository root.
- Preserve all markdown structure: headings, tables, lists, links.
- Leave fenced code blocks, inline code, commands, flags, and identifiers in
  English. Translate the prose around them, including table cell text.
- Commit the file, then run `gt done`.

## Step 2 - Create the review bead

One more task bead:

- Review `README.de.md` against the English `README.md` for accuracy, tone, and
  complete section coverage.
- Confirm no code, commands, or identifiers were translated. Fix anything wrong.
- Append exactly this line to the end of `README.de.md`:

  `Reviewed by: polecat-reviewer`

- Commit, then run `gt done`.

**This bead must be blocked by the German translation bead.** Use a blocked-by
dependency so the scheduler holds it until German closes. Do not approximate
this with ordering, priority, or a manual wait. It is the one thing the demo
exists to show.

## Step 3 - Group them

Put all 11 beads in a convoy named `README in 10 languages`.

## Step 4 - Enqueue

Sling the 10 translation beads to `gtdemo` with `--agent claude-haiku`.
Sling the review bead to `gtdemo` on the default runtime.

The scheduler is in deferred mode with a cap of 10, so these enqueue rather than
spawn. **Do not dispatch.**

## Step 5 - Report

Show `gt scheduler list` and confirm:

- 11 beads scheduled.
- The review bead reads BLOCKED.

Then stop and wait. A human dispatches.

## Notes

- Polecat names come from the `actors` namepool theme, already installed. Do not
  create polecats by name; the pool assigns them.
- If anything is ambiguous or a command fails, stop and say so rather than
  improvising around it.
