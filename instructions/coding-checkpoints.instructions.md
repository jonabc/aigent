---
applyTo: "**"
---

# Checkpoint-driven development

Use checkpoints to develop and validate small increments, and commits to organize code for review. This process defines the validation, independent review, human approval, and handoff gates between implementation and integration.

## Checkpoints are not commits
- Checkpoints divide development into small, verifiable chunks.
- A checkpoint can contain several related edits or tasks. A rename or comment edit does not automatically start a new checkpoint.
- Commits package built code into logical, reviewable chunks for others.
- No one-to-one mapping: a validated checkpoint may produce a new commit, amend earlier commits, or span several commits.
- A checkpoint is a review boundary, not automatic permission to commit, rewrite history, or push.

## Before implementation
- Read the latest handoff; inspect branch, HEAD, and existing changes.
- Agree on the behavior to prove, acceptance criteria, concrete entry points, ownership boundaries, constraints, and non-goals.
- When requirements change, update the checkpoint contract before coding; identify which tests, reviews, and approvals need renewal.
- Distinguish approved decisions from proposals. Do not reopen accepted tradeoffs without new evidence.
- Identify concrete inputs or execution paths that could defeat the proposed approach, and state their expected behavior before implementing it.
- Verify consequential assumptions about existing callers and external behavior through source, documentation, or a focused experiment. Keep unresolved assumptions visible.
- Use a targeted peer critique when meaningful design uncertainty would benefit from another perspective; do not require a separate full review of every plan.
- Reuse applicable passing baseline evidence. Run baseline tests when that evidence is absent or invalidated; separate existing failures from regressions.

## Build and validate
- Implement one bounded behavior change; avoid unrelated cleanup or speculative redesign.
- For new or changed behavior, use TDD: write or update a regression test first, verify it fails for the expected behavioral reason, implement the change, then verify it passes.
- Mechanical renames, comments, and formatting do not require new behavior tests; use existing checks to preserve behavior.
- Exercise actual behavior; do not mock away the logic being verified.
- Run the smallest existing tests, lint, and type/build checks covering the change, as applicable. Include affected integration tests when behavior crosses those boundaries.
- Validate coherent changes rather than every individual edit. Broaden checks when failures, changed scope, or unresolved concerns warrant it, not by default.
- Record exact commands/results, skips, and environmental blockers. Green tests are evidence, not proof of completeness.

## Review gates
- **Self-review:** inspect each increment and its affected callers. Before integration, inspect the full checkpoint diff and trace relevant paths through completion. Tests of a method's body do not cover callers that skip it.
- **Competing review:** obtain one independent defect-finding review of the complete behavior-changing checkpoint before integration, not a full review after every task or edit. Mechanical-only changes do not require an independent review by default.
  - Give the peer requirements, accepted limitations, diff scope, and concrete questions. Distinguish verified facts from assumptions; do not present the author's explanation as proof of correctness.
  - Ask the peer to derive caller paths and find counterexamples independently. Investigate plausible concerns before deciding which are supported findings.
  - Review correctness, regressions, maintainability, ownership boundaries, and relevant authorization.
  - For stateful/async changes, trace ordering, early returns, skipped calls, partial failures, retries, duplicates, flag rollback, and delayed completion.
- **Reconcile findings:** treat peer reports as claims to evaluate, not automatic facts or blockers. Map each to an agreed requirement and a concrete execution path with file/function references.
  - Label evidence as reproduced, statically traced, or hypothetical; reproduce when feasible, without dismissing clear static evidence.
  - Record each finding's disposition: fixed, open blocker, follow-up, accepted limitation, or not substantiated, with reasons. Do not invent stronger requirements or silently downgrade blockers.
  - Fix blockers and rerun affected checks. Obtain a targeted peer recheck when a substantive fix invalidates earlier review; do not restart unrelated review work.
  - Otherwise mark the checkpoint blocked unless the human explicitly approves a narrower contract or accepts the risk.
- **Human review:** present outcome, meaningful diff, evidence, unresolved risks, and proposed commit allocation. Wait for explicit approval before creating or amending any local commit, rebasing, pushing, or otherwise integrating the checkpoint.
- Track implementation, validation, peer review (or why it is not required), human approval, and integration separately. Passing tests or completing a review alone does not make a checkpoint ready to integrate.
- Later substantive edits invalidate affected validation/review and require renewed approval before integration. Mechanical follow-ups require focused checks, not an automatic new full review.

## Integrate after approval
- Do not create or amend a local commit until the human review gate has passed.
- Assign each hunk to the commit where it belongs logically, not when it was written.
- Preserve unrelated work. Back up history before approved amendments/rebases.
- Preserve reviewable intermediate commits; account for dependencies between hunks.
- Verify the final tree matches the reviewed checkpoint; rerun checks for conflict resolutions or changed behavior.
- Report resulting commits and worktree state. Push only when authorized.

## Save a resumable checkpoint
- Save the state of the current checkpoint after every 3-5 substantive
  back-and-forth exchanges, before pausing, when an approved requirement changes,
  or on demand.
- Do not rewrite the checkpoint when no meaningful state has changed.
- Record branch/HEAD, changed files, the current contract, validation evidence, finding dispositions, gate status, and next action.
- Record rejected approaches and why; clearly supersede stale decisions.
- Save locally before pausing; state whether artifacts are committed/pushed.
