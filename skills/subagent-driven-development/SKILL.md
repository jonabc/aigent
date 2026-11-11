---
name: subagent-driven-development
description: Use when executing implementation plans with independent tasks in the current session
---

# Subagent-Driven Development

Execute independent implementation tasks with fresh context, focused validation, and implementer self-review. Use the [checkpoint guidance](../../instructions/coding-checkpoints.instructions.md) for independent review before integration.

**Core principle:** Verify each behavior as it is built; review the integrated checkpoint independently rather than repeating full reviews after every task.

## When to Use

- Have an implementation plan with multiple tasks
- Tasks are substantial, mostly independent, and benefit from separate context
- Staying in current session (not parallel worktrees)

**Not for:** Tightly coupled tasks that need shared context, small edits better handled directly, or parallel session work.

## The Process

### 1. Extract All Tasks

Read the plan once. Extract all tasks with full text. Create TODO list:

```
- [ ] Task 1: [name] - [brief description]
- [ ] Task 2: [name] - [brief description]
...
```

### 2. Per Task: Implement

Treat each task as fresh context:

1. **Questions first** - Before starting, identify anything unclear. Ask now, not later.
2. **Implement with TDD** - For new or changed behavior, write a failing test,
   verify the expected behavioral failure, implement the smallest complete fix,
   verify the test passes, and refactor if needed. Mechanical edits use existing
   focused checks without adding new behavior tests.
3. **Self-review** - Check completeness, quality, discipline before reporting
4. **Do not commit yet** - Complete the review and human approval gates first.

### 3. Per Task: Focused Self-Review

Per-task checks are implementer self-review and focused validation, not separate independent reviews.

Check specification compliance and code quality together against the actual code:

| Check | Question |
|-------|----------|
| Missing | Did I implement everything requested? |
| Extra | Did I add things not requested? |
| Misunderstood | Did I interpret requirements correctly? |
| Behavior | Do tests exercise the real caller and changed logic? |
| Quality | Does the change preserve relevant boundaries and follow existing patterns? |

The lead agent must verify delegated work rather than treating implementer reports
as proof. This does not require separate specification and quality review agents.

Fix blockers and rerun affected checks. Report concrete concerns and evidence,
not mandatory review templates for every small edit.

### 4. Mark Complete, Next Task

Update the TODO list after the task's relevant checks and self-review are complete.
Proceed to the next task with fresh context. Completing a task does not require a
commit or a separate full review first.

### 5. Final Independent Review

Before integrating a behavior-changing checkpoint, obtain one independent review
of the complete implementation and relevant callers. Follow checkpoint guidance
for review scope, findings reconciliation, and targeted rechecks after substantive
fixes. Mechanical-only changes do not require independent review by default.

### 6. Human Review and Commit

Present the checkpoint's meaningful diff, validation evidence, review findings, and
proposed commit allocation. Wait for explicit approval before creating or amending
local commits.

After approval, organize logical commits for the checkpoint; do not require one
commit per implementation task.

### 7. Finish

Report commit and worktree state. Push, merge, or create a PR only when authorized.

## Quick Reference

| Phase | What | Gate |
|-------|------|------|
| Implement | TDD and self-review | Questions answered |
| Self-Review | Code vs requirements and quality | Actual code and affected callers checked |
| Next Task | Fresh context | Relevant checks passed, no unresolved blockers |
| Final Review | Complete behavior-changing checkpoint | Independent findings reconciled |
| Human Review | Diff, evidence, findings, and commit allocation | Explicit approval to commit |
| Commit | Logical commits for the checkpoint | Human approval received |

## Prompt Templates

### Implementer Mindset

When implementing a task, follow this structure:

```
Task N: [task name]

## Task Description
[Full text from plan]

## Before Starting
- Any questions about requirements?
- Anything unclear?
- Ask now, not during implementation.

## Implementation
For new or changed behavior:
1. Write the failing test first
2. Verify it fails for the expected behavioral reason
3. Write minimal code to pass
4. Verify it passes
5. Refactor if needed
6. Prepare the diff and evidence for review

For mechanical edits, report relevant existing checks instead of a red/green cycle.

## Self-Review Before Reporting
- Completeness: Everything from spec?
- Quality: My best work?
- Discipline: Only what was requested?
- Testing: Tests verify behavior?

## Report
- What I implemented
- Test results
- Files changed
- Any concerns
```

### Final Reviewer Mindset

```
## Reviewing the Complete Checkpoint

Requirements: [user-visible behavior and approved constraints]
Scope: [complete checkpoint diff and relevant entry points]
Evidence: [verified facts, separate from assumptions]
Questions: [concrete risks or unresolved concerns]

Derive caller paths independently; do not treat the author's explanation as proof.
Look for concrete counterexamples, then investigate the strongest concerns.

Check:
- [ ] Relevant callers reach the changed logic and complete correctly
- [ ] Required behavior and boundary cases hold
- [ ] No extra features added
- [ ] Tests verify real behavior
- [ ] Ownership, authorization, and applicable failure paths are preserved
- [ ] Changes follow existing patterns without unrelated redesign

Report supported findings with file:line, a concrete failing path, and evidence.
Separate hypotheses from demonstrated defects. Do not turn accepted limitations
into stronger requirements.
```

## Red Flags

**Never:**
- Skip relevant tests or self-review
- Integrate with unresolved blockers
- Trust implementer reports without verification
- Skip questions to "save time"
- Create or amend a commit before explicit human approval

**If stuck:**
- Ask questions - don't guess
- Get clarification before proceeding
- Don't implement multiple interpretations "just in case"

## Integration

**Uses:**
- **writing-plans** - Creates plans this skill executes
- **Checkpoint guidance** - Defines proportional validation, independent review, and integration approval

**Ends with:**
- Reviewed checkpoint ready for human approval; integrate only as authorized
