---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code. Triggers on requests to plan implementations, create action plans, or break down complex features.
---

# Writing Plans

## Overview

Write actionable implementation plans grounded in the repository's existing code, callers, and tests. Resolve material uncertainty before prescribing an implementation.

**Core principle:** Each task delivers a bounded, verifiable outcome. Test-driven development is mandatory for new or changed behavior: write the test, verify the expected failure, implement the change, and verify it passes.

Display the complete actionable plan inline. Include code where it clarifies a difficult decision; a complete speculative implementation is not required.

## Before Choosing an Approach

- Inspect the relevant callers, existing helpers, test setup, and documented commands.
- Separate verified facts, assumptions, approved constraints, and open questions.
- Identify concrete counterexamples and their expected results before committing to a design.
- Verify external behavior that correctness depends on through source, documentation, or a focused experiment. Plan investigation first when that evidence is missing.
- Use targeted peer critique for meaningful design uncertainty, not a full review of every plan. Follow the [checkpoint guidance](../../instructions/coding-checkpoints.instructions.md) for validation and integration review.

## Plan Header (Required)

```markdown
# [Feature Name] Implementation Plan

**Goal:** [One sentence]
**Acceptance criteria:** [Observable behavior, including relevant counterexamples]
**Verified context:** [Existing entry points, helpers, tests, and supporting evidence]
**Assumptions and open questions:** [Unverified details and how they will be resolved]
**Constraints and non-goals:** [Approved boundaries]

---
```

## Task Structure (Required)

For each behavior-changing task, plan the following red/green sequence using the repository's actual test framework and commands. Include precise test setup and assertions or runnable test code. Mechanical tasks need only existing checks relevant to preserving behavior.

```markdown
### Task N: [Component Name]

**Behavior:** [Input, expected result, and relevant failure or boundary case]
**Dependencies:** [Actual prerequisites, if any]

**Files:**
- Create: [Exact path, only if needed]
- Modify: [Exact existing path and relevant entry point]
- Test: [Verified existing test location]

**Step 1: Write the failing test**

[Concrete setup, action, and assertions proving the required behavior]

**Step 2: Run test to verify it fails**

[Verified test command and expected behavioral failure, not an environment or dependency failure]

**Step 3: Write minimal implementation**

[Existing caller/helper to change, the decision or state change, and behavior to preserve]

**Step 4: Run test to verify it passes**

[Same test command and expected passing assertions; affected checks appropriate to this outcome]
```

Task completion is not an automatic commit or independent-review boundary. Group related edits into a checkpoint and preserve explicit human approval before integration.

## Requirements

| Requirement | Example |
|-------------|---------|
| Exact file paths | `src/auth/jwt.ts`, NOT "auth file" |
| Concrete behavior | Input, expected output, and a relevant counterexample |
| Exact commands | Commands verified against this repository's test runner |
| Expected results | The assertion that fails before the fix and passes afterward |
| TDD structure | Test first, verify expected failure, implement, verify pass |
| Integration | Checkpoint-level review and explicit human approval before commits |

## Anti-Patterns

| ❌ Wrong | ✅ Right |
|----------|----------|
| "Implement authentication" | Bounded behavior outcomes, each with a red/green test |
| "Add to your config file" | `config/auth.ts:15-20` |
| "Write tests for the feature" | Concrete setup, action, and expected assertions in Step 1 |
| "Add error handling" | Name the failing path, expected result, and regression test |
| Guessing a framework or helper | Verify repository definitions and usages first |

## When Context Is Missing

1. Search the repository and relevant documentation before assuming paths, APIs, frameworks, or commands.
2. Resolve consequential assumptions with a focused investigation or experiment.
3. If material ambiguity remains, ask the user before proposing code.
4. Record unresolved questions as questions, not implementation instructions.

## Plan Output

Display the full actionable plan inline. Show every task with:
- Exact file paths (both source AND test files)
- Required behavior and concrete test cases for behavior-changing tasks
- Verified commands with expected results

Do not hide required plan details behind a summary table or a separate artifact.

Persist the plan in session storage or an established checkpoint artifact. Do not create repository planning files without user approval.

## Execution Handoff

Obtain any required implementation approval before executing the plan. Discussion of a plan is not permission to implement or commit it.

When executing:
- Complete one task fully before starting next
- Follow the red/green sequence for each new or changed behavior
- Use focused checks for mechanical edits and checkpoint-level integration review
- Create or amend commits only after explicit human approval, not automatically after each task
