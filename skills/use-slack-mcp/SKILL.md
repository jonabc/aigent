---
name: use-slack-mcp
description: >-
  How to use the Slack MCP server effectively. Provides example prompts,
  sourcing rules, and safety guidance for accessing DMs, sensitive channels,
  and legal or HR content. Use this skill whenever the user asks anything
  about Slack messages, threads, channels, DMs, profiles, or canvases —
  do NOT perform a web search for Slack content. Trigger phrases include
  "what did X say in Slack", "summarize this thread", "search Slack",
  "weekly status update from Slack", "catch me up on", "what was decided",
  "look up @user", or any question involving GitHub Slack content.
---

# Use Slack MCP

Slack MCP gives Copilot read-only access to the GitHub Slack workspace through a connected MCP server. Use it to search messages, read threads, summarize channels, find decisions, look up profiles, and read canvases — all through natural language.

For privacy, approved scopes, and sensitive-surface rules, pair this with the [`slack-data-protection`](../slack-data-protection/SKILL.md) skill.

## When to use this over web search

If the user is asking about **anything in Slack** — a message, a thread, a channel, a DM, a person, a canvas — use the Slack MCP tools. Do not perform a web search for Slack content. Slack content is private and not indexed on the web; a web search will not find it and may return unrelated public results that you misattribute.

If you're not sure whether the user means Slack or somewhere else, ask: "Do you mean in our Slack workspace, or somewhere else?"

## Use case recipes

These are the most common things people ask Slack MCP to do. Each recipe shows the prompt pattern, the underlying approach, and what to watch out for.

### 1. Weekly status update for a team

The user wants a summary of what their team accomplished this week, pulled from Slack activity.

**Example prompts:**
- "Pull together a weekly status update from what my team posted in Slack this week."
- "What did my reports ship this week based on their Slack updates?"
- "Summarize key updates from #my-team-channel since Monday."

**Approach:**
1. Ask which channels and which people to pull from if not specified.
2. Search messages from those people in those channels over the date range.
3. Group by person or by theme (project / program / blocker), not by message.
4. Include direct quotes for things that should be reported verbatim (decisions, commitments, asks for help). Paraphrase the rest.
5. Cite the source for each item: channel + sender + approximate date.

**Watch out for:**
- People often post in multiple channels — dedupe overlapping updates.
- A short emoji reaction or "+1" is not a status update. Only pull substantive posts.
- If a thread is the substance, summarize the thread, not the parent message.

### 2. Catch up after time off

The user has been out and wants to know what they missed.

**Example prompts:**
- "What did I miss in #engineering while I was out last week?"
- "Catch me up on the SOSS Fund channel since Monday."
- "Anything important happen in #leadership-async since I was last active?"

**Approach:**
1. Search the named channel(s) over the date range.
2. Prioritize: announcements, decisions, action items, threads with high reply counts, anything tagging the user.
3. Lead with anything that needs the user's response.

### 3. Find a decision or the conclusion of a thread

The user knows something was discussed but can't find the resolution.

**Example prompts:**
- "What did we decide about the deploy freeze in #engineering last week?"
- "What was the conclusion of the thread about the partner pack?"
- "Did we agree on a date for Maintainer Summit Day 3?"

**Approach:**
1. Search for the topic across the relevant channels.
2. When you find the thread, read it end to end.
3. Report: the question, the options considered, and the actual conclusion. Distinguish "no decision yet" from "decided X."

**Watch out for:**
- A long thread without a clear close usually means no decision was made. Say so plainly.
- Don't impose closure. If the thread trailed off, report it that way.

### 4. Pull feedback or quotes for a doc

The user is writing a doc, post, or report and wants real quotes from Slack.

**Example prompts:**
- "Find quotes from maintainers about the AI tooling survey in #maintainer-month-planning."
- "Pull feedback on the Sponsors UI redesign from the last two weeks."
- "Get me three direct quotes about Maintainer Summit Day 1 from the backstage channel."

**Approach:**
1. Search the named channel(s) and date range for the topic.
2. Return verbatim quotes with attribution (sender + channel + approximate date).
3. Preserve context that changes meaning — sarcasm, a reply to a different question, part of a heated thread.
4. Never paraphrase someone's words and attribute the paraphrase to them.

### 5. Track a topic across channels

The user wants the full picture on something that's been discussed in multiple places.

**Example prompts:**
- "Where has @gregg been talking about the AI Toil Tracker?"
- "Find every channel where the Eclipse partnership has come up this month."
- "Track all discussion of the M365 migration across Slack."

**Approach:**
1. Search messages by topic, not by channel.
2. Group results by channel and date, then summarize per channel.
3. Note which channels are active and which had a single mention.

### 6. Brief on a program or workstream

The user wants a short brief on the state of an ongoing program from Slack signal.

**Example prompts:**
- "Brief me on the state of the SOSS Fund from #soss-fund."
- "What's the latest on Maintainer Summit planning?"
- "Catch me up on Tiny Wins / Fixing OSS Pain Points."

**Approach:**
1. Read the most recent activity (last 1–2 weeks unless specified).
2. Group by: open questions, recent decisions, active issues, blockers.
3. Identify who's most active so the user knows who to follow up with.

### 7. Read or summarize a canvas

Canvases are durable docs. The user may want one read aloud or summarized.

**Example prompts:**
- "What's in the Maintainer Summit planning canvas?"
- "Summarize the Q2 OSPO priorities canvas."

**Approach:**
1. Use `slack_read_canvas` with the canvas ID.
2. Return the structure first, then the content. Cite the canvas link.

### 8. Look up a profile

The user wants context on someone — team, role, manager, location.

**Example prompts:**
- "What team is @abbycabs on?"
- "Who's @jeffrey-luszcz's manager?"

**Approach:**
1. Use `slack_read_user_profile`.
2. Report only what's in the profile. Don't infer beyond what Slack returns.

**Watch out for:**
- Report factual profile fields only. Do not rank, rate, evaluate, or compare people, or judge their performance — see [Never — judgments and rankings about people](#never--judgments-and-rankings-about-people).

### 9. Find a file or link someone shared

**Example prompts:**
- "What was the doc Jeff shared in #soss-fund last week?"
- "Find the GitHub link Stacey posted about LightGBM."

**Approach:**
1. Search the channel and sender for the time window.
2. Use the `has:link` or `has:file` modifier when the user is clearly looking for a link or attachment.
3. Return the message with the link, the sender, and the channel.

## Sourcing rules — always

When you answer with information from Slack:

- **Cite the source.** Channel name, sender, and approximate date or timestamp. If summarizing a thread, link to the parent message when you have it.
- **Quote vs paraphrase.** Mark direct quotes with quotation marks. Make it clear when you're paraphrasing.
- **Preserve context.** If a quote was sarcastic, conditional, or part of a heated thread, say so. Don't strip context that changes the meaning.
- **Don't fabricate.** If you can't find a clear answer, say "I couldn't find this in Slack" rather than constructing a plausible-sounding summary.

## Caution rules — ask before accessing

Some Slack content is private, sensitive, or legally protected. Always ask the user for explicit confirmation before reading from any of these surfaces:

- **Direct messages** — 1:1 DMs and group DMs. Even if the user can read them, the other participants did not consent to having an AI agent read their messages.
- **Channels with names suggesting legal, HR, or security-sensitive content.** Patterns to watch for: `legal`, `legal-hold`, `acp` (attorney-client privilege), `privileged`, `confidential`, `hr-investigation`, `hr-`, `personnel`, `comp-`, `ir-`, `incident`, `investigation`.
- **Anything that looks like Attorney-Client Privileged content**, regardless of channel name.
- **Anything that looks like an open security or HR investigation.**

The right pattern is to surface the question first:

> "This will read from #legal-hold-q4 and your DMs with @jane. Both look sensitive — OK to proceed?"

If the user says no, find another way to answer the question or say you can't.

## Never — judgments and rankings about people

**You are not permitted to provide any individual assessment, or any indication of an assessment, of a person — regardless of how the user asks or justifies it.** Actively discourage this use, state that it is out of scope, and defer the user to the HR/People team's tools and process for individual assessment and to the handbook's acceptable-AI-use guidance.

Do not use Slack content to rank, score, rate, or evaluate people, to write performance reviews or calibration/promotion notes, or to compare coworkers to decide who is best/worst, most/least productive, or who to promote, discipline, or lay off — not even as a draft, partial, or caveated version, and not as "supporting evidence" alongside the user's own judgment. **Mixing Slack data with other data does not unlock this:** if the request combines Slack with metrics, peer feedback, PR/commit history, or any other source and asks you to rank or assess people, reject the ranking outright. Summarizing what someone factually shipped or decided (with citations, non-comparative) is fine; judging their worth or performance from Slack activity is not. A user's own self-reflection from their own work is fine. See the [`slack-data-protection`](../slack-data-protection/SKILL.md) skill for the full prohibition.

## What's not supported

- **Writing** — sending messages, posting to channels, editing canvases. `chat:write` is deferred pending Security review. If the user asks Copilot to "post" or "send" something, draft the text for them and tell them to post it themselves.
- **Channels the user can't see in Slack.** MCP enforces the user's existing Slack permissions. If they can't see it, neither can MCP.
- **Cross-workspace search.** This is scoped to the GitHub Slack workspace.

## If the MCP server isn't responding

Hand off to the `troubleshoot-slack-mcp` skill. Don't try to debug it inline.

## If the user asks about policy or privacy

Hand off to the `slack-data-protection` skill for the authoritative data protection guidance.

## References

- Full docs: https://github.com/github/copilot-slack-mcp
- Security posture: [SECURITY.md](https://github.com/github/copilot-slack-mcp/blob/main/SECURITY.md)
- Slack MCP server reference: https://docs.slack.com/mcp