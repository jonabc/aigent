---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code. Triggers on requests to plan implementations, create action plans, or break down complex features.
---

# Writing Plans

## Overview

Write comprehensive implementation plans assuming the engineer has zero context. Plans must be executable without asking clarifying questions - make reasonable assumptions and document them.

**Core principle:** Each task is one verifiable action (2-5 minutes). Test-first structure is mandatory.

**CRITICAL:** Display the FULL plan content inline in your response. Do NOT just show a summary table - show every step with complete code.

## Plan Header (Required)

```markdown
# [Feature Name] Implementation Plan

**Goal:** [One sentence]
**Assumptions:** [List any assumptions made]
**Tech Stack:** [Key technologies]

---
```

## Task Structure (Required)

Every task MUST follow this exact pattern:

```markdown
### Task N: [Component Name]

**Files:**
- Create: `exact/path/to/file.ts`
- Modify: `exact/path/to/existing.ts:123-145`
- Test: `tests/exact/path/to/test.ts`

**Step 1: Write the failing test**

```typescript
// Complete, runnable test code - not pseudocode
describe('ComponentName', () => {
  it('should specific behavior', () => {
    const result = functionName(input);
    expect(result).toBe(expected);
  });
});
```

**Step 2: Run test to verify it fails**

```bash
npm test -- --grep "specific behavior"
```

Expected output: `FAIL - functionName is not defined`

**Step 3: Write minimal implementation**

```typescript
// Complete, runnable implementation - not "add logic here"
export function functionName(input: InputType): OutputType {
  return expected;
}
```

**Step 4: Run test to verify it passes**

```bash
npm test -- --grep "specific behavior"
```

Expected output: `PASS - 1 test passed`

**Step 5: Commit**

```bash
git add tests/path/test.ts src/path/file.ts
git commit -m "feat(component): add specific feature"
```
```

## Requirements

| Requirement | Example |
|-------------|---------|
| Exact file paths | `src/auth/jwt.ts`, NOT "auth file" |
| Complete code | Full function body, NOT "add validation" |
| Exact commands | `npm test -- --grep "validates token"` |
| Expected output | `FAIL - jwt.verify is not defined` |
| TDD structure | test → verify fail → implement → verify pass → commit |
| Conventional commits | `feat(auth): add JWT verification` |

## Anti-Patterns

| ❌ Wrong | ✅ Right |
|----------|----------|
| "Implement authentication" | 5 separate tasks with test-first for each |
| "Add to your config file" | `config/auth.ts:15-20` |
| "Write tests for the feature" | Complete test code in Step 1 |
| "Add error handling" | Full try/catch with specific error types |
| "General plan" or "Phase 1/2/3" | Concrete tasks with **Task N:** format |

## When Context Is Missing

Proceed with assumptions rather than blocking on clarifying questions:

1. State assumptions explicitly in the plan header
2. Use reasonable defaults (Express for Node.js, Jest for testing, `src/` and `tests/` structure)
3. Provide complete, working code based on those assumptions
4. User corrects assumptions when executing

```markdown
**Assumptions:**
- Using Express.js with TypeScript
- Tests run with Jest
- Source in `src/`, tests in `tests/`
- Standard npm scripts (`npm test`, `npm run build`)
```

## Plan Output

**Display the FULL plan inline in your response.** Show every task with:
- Exact file paths (both source AND test files)
- Complete code snippets
- Exact commands with expected output

**DO NOT** show a summary table and then save the details elsewhere. The FULL plan with all code must be in your response.

Optionally ALSO save to: `docs/plans/YYYY-MM-DD-<feature-name>.md` (or session folder)

## Execution Handoff

After displaying the full plan:

> **Ready to execute task by task. Should I start with Task 1?**

When executing:
- Complete one task fully before starting next
- Run verification after each task
- Commit after each logical unit
