# skills

[![skills.sh](https://skills.sh/b/impankratov/skills)](https://skills.sh/impankratov/skills)
[![GitHub last commit](https://img.shields.io/github/last-commit/impankratov/skills)](https://github.com/impankratov/skills/commits/main)
[![License](https://img.shields.io/github/license/impankratov/skills)](LICENSE)

Personal agent skills for web and general development tasks.

### Git

#### [ledger-rebase](skills/ledger-rebase/SKILL.md)

> _Previously known as `git-rebase-with-ledger`; that name still works and redirects to this one._

After a rebase, the diff hides what clashed and why you picked a side — reviewers are left guessing whether every resolution was correct. This skill makes conflict resolution auditable: one ledger per conflicted path, written before you continue, capturing what each side had, what landed, and why; then project verify and a separate fallout commit. Reviewers get a trail they can read and challenge, not a finished tree to reverse-engineer.

Install: `npx skills add impankratov/skills -g -s ledger-rebase`

#### [fix-review-threads](skills/fix-review-threads/SKILL.md)

Twenty comments on an MR bury the open questions. One thread at a time: proposals and draft replies in chat only until you confirm (`yes` / `ok` / `reply with …`). Fix threads: first confirm implements (commit, push); second confirm posts the reply after you review the code. Q/A posts on one confirm. Auto-continues after send or `skip`/`next`. No MR URL — open MR/PR for the current branch.

Install: `npx skills add impankratov/skills -g -s fix-review-threads`

#### [redo-pr-commits](skills/redo-pr-commits/SKILL.md)

Too many commits on a PR confuse the reviewer — especially when the same code changed multiple times across the series, or follow-up commits undo earlier ones. This rewrites the branch's commits into a review-ready shape: each follow-up lands inside the commit that introduced the code — a fixup-squash when the mapping is clean, a reset-soft rebuild when commits span multiple origins. A backup ref and a byte-identical tree check guarantee nothing is lost, the project's ship gate runs afterwards, and pushing is offered but never done silently.

Install: `npx skills add impankratov/skills -g -s redo-pr-commits`

#### [review-gates](skills/review-gates/SKILL.md)

Reviewers keep repeating the same notes. Mine the next N merged MR/PR threads, propose linter/formatter/type-check rules or docs, stay in chat until you say implement. A cursor under `.review-gates/` remembers how far you got, so the next run takes the newer batch.

Install: `npx skills add impankratov/skills -g -s review-gates`

#### [git-commit](skills/git-commit/SKILL.md)

Your commit history is your changelog. This writes it the way the project expects: changes analyzed, split into logical commits, messages following the project's conventions.

Install: `npx skills add impankratov/skills -g -s git-commit`

#### [git-pr](skills/git-pr/SKILL.md)

Every project wants its MRs a certain way. This reads the project's rules, pushes the branch, and creates the MR on the right target with the right fields.

Install: `npx skills add impankratov/skills -g -s git-pr`

#### [git-backport](skills/git-backport/SKILL.md)

Merged on one line, needed on another — main↔release, hotfix→develop, whatever the project names. Reads port/backport rules, cherry-picks (or follows the doc's path), then loads `git-pr` to open the MR onto the target branch.

Install: `npx skills add impankratov/skills -g -s git-backport`

#### [worktrunk-worktree](skills/worktrunk-worktree/SKILL.md)

A worktree tool needs the worktree manager, not a guessed folder name. This detects whether the repo is Worktrunk-managed and routes branch switches, branch creation, and worktree creation through `wt` — including running the lifecycle hooks in the foreground before the new worktree gets used.

Install: `npx skills add impankratov/skills -g -s worktrunk-worktree`

### Other

#### [extract-issue](skills/extract-issue/SKILL.md)

A Jira or YouTrack ticket is useless in an agent session until it's pulled into a local markdown report with its attachments and linked reference documents. This does exactly that.

Install: `npx skills add impankratov/skills -g -s extract-issue`

#### [simplify-component-inputs](skills/simplify-component-inputs/SKILL.md)

A component that accepts a whole object is coupled to its caller. This finds those call sites, traces which properties the component really uses, and shows you the minimum input surface it needs.

Install: `npx skills add impankratov/skills -g -s simplify-component-inputs`
