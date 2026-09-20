---
applyTo: "**"
---

# Concrete design communication

Explain designs through concrete code paths so the reader can understand what exists, what would change, and why. Keep terminology, execution order, and evidence explicit rather than relying on shared background knowledge.

## Ground explanations in code
- Name actual classes, methods, files, and callers.
- Label APIs as **existing**, **proposed**, or **modified**; never imply a proposal already exists.
- Define abstractions such as "operation," "handler," or "handoff" using concrete names.
- Show the call sequence when execution order matters: `Caller#method -> Service#method -> Job`.
- Distinguish synchronous calls, job enqueueing, and later job execution.
- Keep independent execution paths separate; identify where they actually meet.

## Explain the change
- Start with the behavior being fixed and one concrete failing scenario.
- Identify where the failure occurs, not merely where its effect becomes visible.
- Show what changes, what stays unchanged, and who owns each responsibility.
- Specify inputs, decisions, state writes, outputs, and relevant early exits.
- Verify that the affected method is invoked; correct code inside a skipped method cannot fix the path.
- Distinguish a local fix from compensation in another caller.
- State the tradeoff and remaining uncertainty. Do not present an incomplete design as a solution.

## Make discussion easy to follow
- Answer the specific question first; add only context needed to understand it.
- Use short bullets, a small comparison table, or a concrete before/after example.
- Explain only viable alternatives; recommend one and identify any constraint it changes.
- Support behavioral claims with source locations or observed results.
- Label evidence as reproduced, statically traced, or assumed.
- When corrected, explicitly retract the incorrect claim and give the corrected execution path.
- If discussion becomes confused, stop proposing variations. Restate the agreed facts and exact unresolved question.
- Never repackage a rejected design with a new name as though its objection disappeared.
