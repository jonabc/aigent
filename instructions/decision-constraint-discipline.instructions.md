---
applyTo: "**"
---

# Decision and constraint discipline

Keep development aligned with the current approved requirements, constraints, and tradeoffs. These rules prevent design drift by making conflicts, assumptions, and changes to prior decisions explicit.

## Establish the current contract
- Read the latest requirements, decisions, and handoff before designing.
- Distinguish **requirements**, **constraints**, **approved decisions**, **proposals**, **assumptions**, and **open questions**.
   - Persist these categories in one structured artifact or database with distinct,
     updateable sections or records.
   - Prefer session-persistent storage or an established repository checkpoint
     mechanism.
   - Use a repository-local ignored directory only when one already exists for this
     purpose.
   - Do not modify `.gitignore`, create tracked planning files, or introduce a new
     persistence system without user approval.
   - Never store credentials, sensitive production data, or unrelated conversation
     history.
   - Store enough information for a new session to reconstruct the current
     contract without preserving a conversation transcript.
- Separate required behavior from implementation preferences and accepted limitations.
- Treat historical designs as context, not current instructions.
- Do not turn feature-specific decisions into universal rules.

## Evaluate proposals before presenting them
- Check each proposal against the current contract, ownership boundaries, and rejected approaches.
- Verify the existing implementation before claiming a gap or proposing a replacement.
- Prefer the smallest complete fix; do not satisfy one requirement by silently violating another.
- Keep related decisions discoverable together; avoid hidden coordination across callers.
- Do not invent stronger consistency, recovery, or performance guarantees than requested.
- Respect accepted risks, but do not use them to dismiss unrelated correctness failures.

## Handle conflicts explicitly
- State the exact incompatible requirements and the concrete path exposing the conflict.
- Identify which constraint a proposed solution would relax and its cost.
- Obtain approval before changing agreed behavior, ownership, or architectural constraints.
- Do not claim "no viable solution" when the issue is that current constraints need reconsideration.
- Retain rejected approaches and reasons; revisit only with materially new evidence.
- Reclassify a blocker only with an explicit correction, new evidence, or an approved scope change.

## Keep decisions durable
- Update existing plans and requirements before implementing changed decisions.
- Mark superseded statements clearly; maintain one concise current summary.
- Record accepted tradeoffs, unresolved questions, and approval boundaries.
- Discussion is not implementation approval; validation is not human approval.
- Separate evidence of implementation from evidence that the requirement is satisfied.
- When blocked, preserve the work and state the next concrete decision or investigation needed.
