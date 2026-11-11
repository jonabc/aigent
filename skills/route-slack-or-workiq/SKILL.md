---
name: route-slack-or-workiq
description: >-
  Helps decide whether to query Slack MCP or WorkIQ when both may be available.
  Use when a request could refer to Slack messages versus Microsoft 365
  workplace data such as email, meetings, Teams chats, documents, or people
  context.
---

# Route Slack or WorkIQ

Use this skill when the user is asking a workplace-information question and you need to choose the right source: **Slack MCP** or **WorkIQ**.

The goal is simple:

- use **Slack MCP** for GitHub Slack workspace content
- use **WorkIQ** for Microsoft 365 workplace intelligence
- ask only when the source is genuinely ambiguous

Do **not** use web search for either of these. Both systems expose private, permission-scoped workplace data that a web search cannot reliably answer.

## First decision: what system is the user asking about?

| If the request is about... | Use |
|---|---|
| Slack messages, channels, private channels, DMs, group DMs, threads, canvases, Slack profiles, or "what was said in Slack" | **Slack MCP** |
| Emails, meetings, calendars, Teams chats, Teams meetings, files, SharePoint, OneDrive, M365 documents, or broad workplace context across those sources | **WorkIQ** |

If the user explicitly says **Slack**, names a Slack channel, mentions a thread, a canvas, or a DM, route to **Slack MCP** even if WorkIQ is installed.

If the user explicitly says **email**, **meeting**, **Teams**, **document**, **SharePoint**, **OneDrive**, **calendar**, or asks for broader Microsoft 365 context, route to **WorkIQ**.

## Use Slack MCP when the source is clearly Slack

Strong Slack indicators:

- "in Slack"
- channel names like `#engineering`
- thread, reply, DM, group DM
- canvas
- Slack profile lookups
- "what did X say in Slack?"
- "summarize this Slack thread"
- "search Slack for..."

Use the Slack MCP tools or hand off to [`use-slack-mcp`](../use-slack-mcp/SKILL.md) for search and summarization patterns.

If the request touches DMs or sensitive Slack channels, also apply [`slack-data-protection`](../slack-data-protection/SKILL.md).

## Use WorkIQ when the source is Microsoft 365 work context

Strong WorkIQ indicators:

- email or inbox questions
- meetings, meeting notes, attendees, decisions from a meeting
- Teams chats or Teams channels
- files or documents in SharePoint / OneDrive
- calendar context
- broad people or project context that may span emails, meetings, files, and messages
- "what are X's priorities?"
- "any updates on project Y?"
- "what did we discuss about Z?" when no Slack signal is mentioned

If WorkIQ is available in the current session, use it for these questions.

## Default rule for ambiguous workplace questions

If the user does **not** name Slack and the question sounds like general workplace intelligence, prefer **WorkIQ first when installed**.

Examples:

- "What did Megan say about the launch?"
- "What's the latest on Project Aurora?"
- "Catch me up on the supplier issue."
- "What was decided about the migration?"

Why: WorkIQ can reason across Microsoft 365 work context, while Slack MCP is only for Slack workspace content.

## When to ask a clarifying question

Ask only if the same wording could reasonably mean either Slack or Microsoft 365 and the source matters.

Good clarification:

> "Do you want me to check Slack, or Microsoft 365 sources like email, meetings, Teams, and docs?"

Do **not** ask when the source is already explicit from the user's wording.

## If both sources are useful

Sometimes the best answer is staged:

1. Use **WorkIQ** for broad workplace context.
2. Use **Slack MCP** only if the user also wants GitHub Slack discussion, quotes, or thread-level detail.

Example:

> "Give me the overall status from WorkIQ, then check Slack for any implementation discussion in #engineering."

Do not automatically query both systems unless the user asked for both or the first result makes the second clearly necessary.

## Failure and fallback rules

- If **WorkIQ is not installed or not visible**, do not pretend it is available. Use Slack only for Slack-shaped requests.
- If the user asks for Microsoft 365 context and WorkIQ is unavailable, say that plainly instead of silently substituting Slack.
- If Slack returns nothing and the question still looks like a Microsoft 365 question, switch to WorkIQ if available.
- If WorkIQ returns nothing but the user may mean Slack, say so and check Slack next.

## Quick routing examples

| Request | Route |
|---|---|
| "What did Alice say in Slack about the rollout?" | **Slack MCP** |
| "Summarize the thread in #platform about feature flags." | **Slack MCP** |
| "Find the email where finance approved this." | **WorkIQ** |
| "What was decided in the meeting about the migration?" | **WorkIQ** |
| "What are Priya's priorities this week?" | **WorkIQ** |
| "Catch me up on #eng-infra and any related meeting notes." | **Ask or use both, because the user named both Slack and M365-style meeting content** |

## References

- Slack usage guidance: [`use-slack-mcp`](../use-slack-mcp/SKILL.md)
- Slack privacy guidance: [`slack-data-protection`](../slack-data-protection/SKILL.md)
- Work IQ overview: https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq