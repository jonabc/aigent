---
name: thehub-search
description: Use when searching GitHub internal documentation, company policies, engineering processes, HR guides, or any "how does GitHub do X" questions. Triggers on TheHub, internal docs, GitHub process, company policy.
---

# Searching GitHub Internal Documentation (TheHub)

## Overview

GitHub's internal documentation lives in the `github/thehub` repository. Use GitHub MCP server tools to search and retrieve content.

## When to Use

- Questions about GitHub company processes, policies, or guides
- "How do I do X at GitHub?" questions (expenses, travel, name changes, etc.)
- Engineering fundamentals, incident response, security policies
- HR, IT, or administrative procedures
- Any question that would be answered by internal documentation

## Quick Reference

| Topic | Path in github/thehub |
|-------|----------------------|
| Engineering | `docs/epd/engineering/` |
| Engineering Fundamentals | `docs/epd/engineering/fundamentals/` |
| Incident Response | `docs/epd/engineering/incident-response/` |
| Security | `docs/security/` |
| HR/People | `docs/hr/` |
| Guides (expenses, travel, etc.) | `docs/guides/` |
| How We Work | `docs/how-we-work/` or `docs/epd/engineering/how-we-work/` |
| IT | `docs/it/` |
| Support | `docs/support/` |
| Learning | `docs/learning/` |

## How to Search

**Step 1: Use `search_code` to find relevant files**
```
search_code in github/thehub for: "expense" or "travel" or topic keywords
```

**Step 2: Use `get_file_contents` to read specific docs**
```
get_file_contents from github/thehub path: docs/guides/expenses/index.md
```

## Example Searches

| Question | Search Strategy |
|----------|-----------------|
| Expense reports | `search_code` repo:github/thehub "expense" → read from `docs/guides/expenses/` |
| Incident response | `get_file_contents` from `docs/epd/engineering/incident-response/` |
| Changing name | `search_code` "changing-your-name" or browse `docs/guides/` |
| Security policies | Browse `docs/security/` subdirectories |
| Engineering fundamentals | `docs/epd/engineering/fundamentals/` has all fundamentals docs |

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Guessing answers about GitHub processes | Always search thehub first |
| Searching public docs.github.com | Internal docs are in github/thehub repo |
| Not knowing thehub exists | This repo IS the source for internal docs |
