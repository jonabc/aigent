---
name: reflections-peer-feedback-discovery
description: Build a peer feedback Discovery section for one person from Slack sparkles and GitHub PRs.
disable-model-invocation: true
---
# Peer Feedback Discovery
Build a `### Discovery` section for the person the user names. This is evidence gathering only: do not write feedback or opinions about the person.
The **window** is the last 6 months from today. Every PR and sparkle falls inside it. Compute the cutoff date once and reuse it everywhere.
## Inputs
- `<your-gh-username>`: the user's GitHub username (`gh api user --jq .login`).
- `<your-slack-user-id>`: the user's Slack user ID, like `U01ABCDEF` (`slack-slack_search_users`).
- `<their-gh-username>` and `<their-slack-handle>`: the person's GitHub username and Slack handle.
If any are missing, look them up and confirm with the user before gathering.
## Sources
- **Slack** (`slack-slack_search_public_and_private`). The sparkle query is:
  ```
  from:<@<your-slack-user-id>> ".sparkle" <their-slack-handle> after:<cutoff - 1 day>
  ```
  Use `include_context:false` and `sort:timestamp`, and follow the cursor to the last page. Querying `<@USERID> sparkle` without the quoted `.sparkle` returns mostly unrelated mentions.
- **GitHub** (`gh`):
  ```bash
  gh search prs --author <their-gh-username> --owner github --merged --merged-at ">=<cutoff>" --limit 200 --json repository,number,title,closedAt
  gh search prs --author <their-gh-username> --reviewed-by <your-gh-username> --owner github --created ">=<cutoff>" --limit 200 --json number | jq length
  gh search prs --author <your-gh-username> --reviewed-by <their-gh-username> --owner github --created ">=<cutoff>" --limit 200 --json number | jq length
  ```
  If a count reaches the limit, split the date range. Searches hit secondary rate limits quickly, so add `sleep` between them and retry after a pause.
## Steps
1. **Gather.** Pull their sparkles, merged PRs, and review overlap in both directions. Read the PRs grouped by month and theme. Done when every sparkle in the window and every PR theme is accounted for.
2. **Sort into the three subsections.** *Worked on together* gets work with evidence of the user's involvement: a sparkle, a shared thread, mutual reviews, or the user's own PRs on the same effort. Everything else that stands out goes under *Impressive work I wasn't directly part of*.
3. **Verify.** Reread every claim against its source and cut any inference the evidence does not state (motives, outcomes, "right after X", "so we could Y").
4. **Deliver** the Discovery section in the format below, then a summary in under 100 words: highlights of each subsection, the sparkle count, and anything sensitive you left out.
## Output format
```markdown
### Discovery
**Worked on together**
- Review partners: reviewed ~N of my PRs in the last 6 months and I reviewed ~M of theirs
- <Workstream> (<months>): <what they did>
  - <specific item> ([repo#123](https://github.com/github/repo/pull/123), [#124](...))
**Impressive work I wasn't directly part of**
- <Workstream> (<months>): <what they did> ([repo#123](...))
**Sparkles I gave**
- YYYY-MM-DD: <reason as written> (with <others> | group)
```
- Group PRs by workstream and pick 2 to 5 representative links each; the reader needs signal, not every PR.
- List sparkles newest first. Mark shared ones `(with Name)` or `(group)` for 4+ people.
- State incidents and reverts factually, with the PR that caused and fixed them.
- Write in plain words with commas or colons; use no em dashes.
## Privacy
Keep DMs about someone leaving, compensation, performance opinions, or a third party's opinion of the person out of the output. Use such context only to understand the work, and tell the user what you left out.