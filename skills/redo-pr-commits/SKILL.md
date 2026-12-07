---
name: redo-pr-commits
description: Redo a branch's commit series so it is review-ready — fold fix/test follow-ups into the commits that introduced the code (fixup path), or reset-soft rebuild the series (rebuild path) when commits span multiple origins. Backup ref, tree-identity check, ship gate, push only on confirmation. Use when asked to cleanup or redo PR commits, tidy branch history, or squash review fixes into their origins.
disable-model-invocation: true
---

# Redo PR commits

Rewrite the current branch's commits into a review-ready series: a
reviewer never sees a mistake and its fix as separate steps.

## Invoke

`redo-pr-commits`, `redo PR commits`, `cleanup PR commits`, `cleanup
commits`, `tidy branch history`, `squash review fixes`.

Leading words: **origin** — the commit that introduced the code a later
commit changes; **fixup** — a follow-up commit that corrects or extends
an origin; **paths** — fixup vs rebuild; **tree-identity** — the guard
that nothing was lost.

## Steps

### 0 — Preconditions

- Base: the merge-base of the branch, or a ref the user named. Record it.
- The tracked working tree must be clean; untracked files may stay. A
  dirty tracked tree stops the workflow: report it; do not stash,
  reset, or discard.
- Backup ref before any rewrite:
  `git branch backup/<branch-name>-pre-redo HEAD`. An existing backup
  for the same HEAD needs no duplicate.

**Completion**: base known, tracked tree clean, backup recorded.

### 1 — Choose the path

Default is the **fixup path**. Switch to the **rebuild path** when any
holds:

- a follow-up touches files introduced by different origins
  (cross-target), or its intent is ambiguous;
- the fixup rebase hits conflicts that need judgement beyond the diff;
- the user asks for a rebuild.

State the choice and its reason in one line; no permission needed.

**Completion**: path chosen; every commit in the series is accounted
for by the plan.

### 2a — Fixup path: map and squash

1. List the series oldest-first:
   `git log --reverse --format='%h %s' <base>..HEAD`.
2. For each follow-up (fix, test updates, naming cleanups, refactors of
   branch code) find its origin — the earliest commit in the series that
   introduced the files it touches:
   `git log --reverse --format='%h %s' <base>..HEAD -- <file>` per file.
   A follow-up whose files have different origins gets message intent as
   the tiebreaker; still ambiguous means the rebuild path.
3. Keep chronological order among fixups that share one origin.
4. Run a scripted interactive rebase: write the todo with each origin as
   `pick` and its fixups as `fixup` immediately after, preserving the
   series order otherwise. Point `GIT_SEQUENCE_EDITOR` at a script that
   overwrites the todo file — never an interactive editor.
5. On conflicts resolve from both sides' intent; resolution needing
   judgement beyond the diff switches to the rebuild path. Hairy
   multi-file semantic conflicts: load the `ledger-rebase` skill
   instead.

**Completion**: rebase done; `git log <base>..HEAD` shows only the
origin commits.

### 2b — Rebuild path: reset soft and re-commit

1. `git reset --soft <base>` — the working tree keeps the final state;
   the old series is gone.
2. Re-group files into commits by the original series' own scopes and
   order; the old commit messages already encode the grouping.
3. Commit each group following the **project's own** commit conventions:
   load the project's commit skill, docs, or commitlint config and take
   message format, scopes, and issue-id handling from there — this
   skill carries no message rules of its own.

**Completion**: every tracked change from the backup is committed in
the new series; the tracked tree is clean.

### 3 — Tree-identity check (both paths)

`git diff HEAD <backup-ref> --stat` must be empty. A difference means a
lost change: stop, report what differs, and continue only with the
user's direction. Discarding work needs explicit permission.

**Completion**: diff empty.

### 4 — Verify

Run the project's ship gate for the rewritten series — the checks the
project's own docs require before done. Red checks require a fix, not
weaker assertions.

**Completion**: gate green.

### 5 — Report and offer to push

Report the new series, one line per commit, plus gate results. Offer
to push; push only on an explicit yes. A branch with an upstream is a
rewritten remote: use `--force-with-lease`.

**Completion**: report delivered; pushed only if confirmed.
