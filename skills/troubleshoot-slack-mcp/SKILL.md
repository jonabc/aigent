---
name: troubleshoot-slack-mcp
description: >-
  Diagnoses Slack MCP issues in Copilot CLI or the Copilot GitHub App.
  Covers OAuth failures, missing tools, "not authorized" errors, web search
  fallback when MCP should have been used, manual install ambiguity, and
  cleanup of legacy auto-updating data protection blocks. Use when someone
  says "Slack MCP isn't working", "Copilot can't find Slack", "OAuth keeps
  failing", "Copilot did a web search instead of using Slack", or any
  related issue.
---

# Troubleshoot Slack MCP

Use this when the Slack MCP server isn't behaving as expected. Work through the diagnostic procedure in order — most issues fall out of step 1 or 2.

## Diagnostic procedure

### Step 1: Confirm Slack MCP is configured

Two possible install paths. Check both.

**Plugin install:**

```bash
copilot plugin list
```

If you see `slack-mcp`, the plugin is installed. Skip to step 2.

**Manual install:**

Check `~/.copilot/mcp-config.json` for an `mcpServers.slack` entry pointing to `https://mcp.slack.com/mcp` with `oauthClientId: 12348411142.11062036567072`.

If neither shows Slack, hand off to `setup-slack-mcp` to install.

If both show it, that's a duplicate config — recommend the user uninstall one. Prefer plugin over manual:

```bash
copilot plugin uninstall slack-mcp        # if removing plugin
# OR remove the slack entry from ~/.copilot/mcp-config.json
```

### Step 2: Confirm the MCP tools are visible to Copilot

In Copilot CLI, ask:

> "List the MCP tools available."

You should see tools whose names start with `slack_` (e.g., `slack_search_public`, `slack_read_thread`, `slack_read_channel`, `slack_read_user_profile`, `slack_read_canvas`).

If no `slack_` tools appear:
- Restart the terminal session — MCP tools load on session start.
- If on the GitHub App, restart the app.
- Re-check step 1.

### Step 3: Confirm OAuth completed

The first Slack MCP query opens a browser for OAuth. If the user never saw a browser prompt:

- They may need to trigger a Slack query first. Ask them to try: "Search Slack for a message about anything."
- A blocked browser, popup blocker, or headless environment can prevent the OAuth window from opening.
- If they completed OAuth previously and it now fails, the stored token may be expired. Have them sign out of Slack in the OAuth flow when it appears next, then re-authorize.

### Step 4: Confirm Slack permissions

If queries return "not authorized" or empty results:

- The user's existing Slack permissions apply. They cannot read channels they're not in.
- Ask them to verify in Slack directly that they can see the channel or DM in question.
- For private channels, they must already be a member.

### Step 5: Confirm plugin version

If the user has the plugin installed but is missing newer skills (`use-slack-mcp`, `slack-data-protection`, `troubleshoot-slack-mcp`):

```bash
copilot plugin update slack-mcp
```

Then restart the terminal.

## Common errors

| Symptom | Most likely cause | Fix |
|---------|------------------|-----|
| Copilot does a web search instead of calling Slack MCP | MCP tools not loaded, or agent doesn't recognize the question as a Slack query | Confirm tools are visible (step 2). If yes, rephrase the question to be explicit: "In Slack, search for X." |
| OAuth browser never opens | First-time OAuth not yet triggered, or blocker | Ask user to run a Slack query. Check for popup blocker or headless environment. |
| OAuth scope checkboxes | Expected Slack behavior, not a bug | Slack shows scope checkboxes for apps with optional scopes. The user can deselect optional scopes. |
| "Not authorized" / empty results | Slack permission gap | Verify the user can access the channel/DM directly in Slack. |
| Tools missing after install | Session not restarted | Restart Copilot CLI or the GitHub App. |
| Two `slack` configurations | Plugin + manual install both present | Uninstall one. Plugin is preferred. |
| Plugin commands missing newer skills | Outdated plugin version | `copilot plugin update slack-mcp` then restart. |

## Legacy cleanup

Earlier versions of this plugin auto-modified the user's `~/.copilot/copilot-instructions.md` to install a static "Sensitive Channel Policy" block or an "Auto-Updating Data Protection" block that fetched a policy from this repo every session. **Both mechanisms have been retired.**

If a user is hitting weird behavior, leftover legacy blocks may still be in their instructions file. Help clean them up — but do this carefully and only with explicit consent.

### Procedure

1. Read `~/.copilot/copilot-instructions.md` if it exists. If it doesn't, there's nothing to clean up.
2. Search for either of these markers:
   - `## Slack MCP — Sensitive Channel Policy`
   - `## Slack MCP — Auto-Updating Data Protection`
3. If neither is present, stop. The file is clean.
4. If one or both are present, show the user the exact block(s) you want to remove. Wait for explicit confirmation before editing.
5. After confirmation, remove **only** the matched block (from the heading down to the next `##` heading or end of file). Preserve every other line, including the user's own custom Slack guidance, if any.
6. Save the file. Read it back to confirm.

**Do not silently edit `~/.copilot/copilot-instructions.md`.** If the user is uncertain, leave the file alone and explain what the block does and that it's safe to remove.

## Clean reinstall (last resort)

Only when nothing else works.

**Plugin path:**

```bash
copilot plugin uninstall slack-mcp
copilot plugin install github/copilot-slack-mcp
```

Restart the terminal.

**Manual path:**

Edit `~/.copilot/mcp-config.json` and remove only the `slack` entry from `mcpServers`. **Do not delete the whole file** — it may contain other MCP server configurations the user depends on. Save the file, then re-run setup via the `setup-slack-mcp` skill.

## When to escalate

If the user has worked through this and is still stuck:

- File an issue at https://github.com/github/copilot-slack-mcp/issues with the diagnostic output.
- For OAuth or scope issues that look like a Slack platform problem, link to the issue from `#slack-mcp-help` (or whichever support channel is current).
- For Security questions (sensitive channels, scopes, write access), reference [SECURITY.md](https://github.com/github/copilot-slack-mcp/blob/main/SECURITY.md) and [security-grc-reviews#3354](https://github.com/github/security-grc-reviews/issues/3354).

## References

- Full docs: https://github.com/github/copilot-slack-mcp
- Security posture: [SECURITY.md](https://github.com/github/copilot-slack-mcp/blob/main/SECURITY.md)
- FAQ: [FAQ.md](https://github.com/github/copilot-slack-mcp/blob/main/FAQ.md)