---
name: subagent-driven-development
description: Use when executing implementation plans with independent tasks in the current session
---

# Subagent-Driven Development

Execute plans by treating each task as fresh context, with two-stage review after each: spec compliance first, then code quality.

**Core principle:** Fresh context per task + two-stage review (spec then quality) = high quality, fast iteration.

## When to Use

- Have an implementation plan with multiple tasks
- Tasks are mostly independent
- Want quality gates between tasks
- Staying in current session (not parallel worktrees)

**Not for:** Tightly coupled tasks that need shared context, or parallel session work.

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
2. **Implement with TDD** - Write a failing test, verify the failure, implement the
   smallest complete fix, verify the test passes, and refactor if needed.
3. **Self-review** - Check completeness, quality, discipline before reporting
4. **Do not commit yet** - Complete the review and human approval gates first.

### 3. Per Task: Spec Compliance Review

**CRITICAL: Do this BEFORE code quality review. These are TWO SEPARATE reviews.**

Verify implementation matches spec exactly:

| Check | Question |
|-------|----------|
| Missing | Did I implement everything requested? |
| Extra | Did I add things not requested? |
| Misunderstood | Did I interpret requirements correctly? |

**Do NOT trust self-reports.** Read actual code. Compare to spec line by line.

**Format your spec review explicitly:**
```
## Spec Compliance Review

Checking requirements:
- [ ] Requirement 1: [status - found/missing]
- [ ] Requirement 2: [status - found/missing]
...

Result: ✅ Spec compliant / ❌ Issues: [specific gaps]
```

**If issues found:** Fix them. Re-review. Repeat until ✅.

### 4. Per Task: Code Quality Review

**Only after spec compliance passes. This is a SEPARATE review.**

**Format your quality review explicitly:**
```
## Code Quality Review

(Spec compliance: ✅ PASSED - proceeding to quality review)

Checking:
- [ ] Tests verify real behavior
- [ ] Code is clean and maintainable
...

Issues:
- Critical: [list]
- Important: [list]
- Minor: [list]

Result: ✅ Approved / Fix [issues] and re-review
```

### 5. Human Review and Commit

Present the completed task, meaningful diff, validation evidence, and both review
results to the user. Wait for explicit approval before creating or amending a local
commit.

After approval, create one logical commit for the task.

### 6. Mark Complete, Next Task

Update TODO list. Proceed to next task with fresh context.

### 7. Final Review

After all tasks: Review entire implementation for consistency.

### 8. Finish

Use finishing workflow (merge, PR, or keep branch).

## Quick Reference

| Phase | What | Gate |
|-------|------|------|
| Implement | TDD and self-review | Questions answered |
| Spec Review | Code vs spec comparison | ✅ Spec compliant |
| Quality Review | Clean code check | ✅ Approved |
| Human Review | Diff, evidence, and review results | Explicit approval to commit |
| Commit | One logical commit per task | Human approval received |
| Next Task | Fresh context | Reviews passed, approval received, and task committed |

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
1. Write failing test
2. Verify it fails
3. Write minimal code to pass
4. Verify it passes
5. Refactor if needed
6. Prepare the diff and evidence for review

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

### Spec Reviewer Mindset

```
## Reviewing Spec Compliance

Task spec: [requirements]
Claimed implementation: [from report]

CRITICAL: Do NOT trust the report. Verify by reading code.

Check:
- [ ] All requirements implemented (read code, not report)
- [ ] No extra features added
- [ ] Interpretation matches intent

Result: ✅ Spec compliant / ❌ Issues: [list with file:line]
```

### Code Quality Reviewer Mindset

```
## Reviewing Code Quality

(Only if spec compliance passed)

Check:
- [ ] Tests verify real behavior
- [ ] Code is clean and maintainable
- [ ] Names are clear and accurate
- [ ] No magic numbers/strings
- [ ] Follows codebase patterns

Issues:
- Critical: [must fix]
- Important: [should fix]
- Minor: [nice to fix]

Result: ✅ Approved / Fix issues and re-review
```

## Red Flags

**Never:**
- Skip reviews (spec OR quality) - **even if asked to "hurry" or "trust the code"**
- Proceed with unfixed issues
- Trust implementer reports without verification
- Start quality review before spec compliance passes
- Move to next task with open issues
- Skip questions to "save time"
- Combine spec compliance and code quality into one review
- Create or amend a commit before explicit human approval

**If asked to skip reviews:**
Push back explicitly: "Reviews are mandatory in this workflow. I'll implement the task AND include the review steps."

**If stuck:**
- Ask questions - don't guess
- Get clarification before proceeding
- Don't implement multiple interpretations "just in case"

## Integration

**Uses:**
- **writing-plans** - Creates plans this skill executes

**Ends with:**
- Merge locally, create PR, or keep branch
