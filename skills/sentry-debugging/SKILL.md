---
name: sentry-debugging
description: >
  Investigate production errors and incidents using Sentry for dependabot services, the github monolith, and related projects.
  Use this skill when debugging error spikes, correlating Sentry issues with Datadog metric anomalies,
  investigating SLO breaches, or tracing root causes of failures across the multiple projects.
---

# Sentry Debugging Skill

This skill helps investigate errors and incidents in Sentry.
Use it when correlating error spikes with performance degradation, SLO breaches, or user-reported issues.

## Overview

Production errors are tracked across many Sentry projects, generally a repo will have a 1:1 mapping with a Sentry project.  Check if a project exists for the repository you are investigating, and if not prompt the user for the project that should be queried.

An exception to this is the `github-killed-queries` project, which does not have a corresponding repository and specifically tracks errors related to killed DB queries.

Before making any Datadog MCP call, follow the `datadog-metrics` skill, including
its query-purpose and approval requirements.

## Organization & Region

- **Organization slug**: `github`
- **Region URL**: `https://us.sentry.io`

Always pass both `organizationSlug` and `regionUrl` to Sentry MCP tools.

## Investigation Workflow

### Step 1: Identify the Time Window

Before querying Sentry, establish the incident window from other sources:
- Datadog metrics (SLO breach timing, error rate spikes, throughput drops)
- User reports or incident timelines
- Deploy timestamps from GitHub in the relevant repositories

### Step 2: Search for New Issues in the Window

New issues appearing during an incident often point directly to the root cause:

```
# Find issues first seen during the incident window
search_issues(
  organizationSlug: "github",
  regionUrl: "https://us.sentry.io",
  projectSlugOrId: "dependabot-api",  # or another project name
  query: "is:unresolved firstSeen:-24h",
  sort: "new"
)
```

Useful query patterns:
- `firstSeen:-24h`: issues that first appeared in the last 24 hours
- `firstSeen:>2026-05-27T00:00:00Z firstSeen:<2026-05-28T00:00:00Z`: issues first seen on a specific day
- `is:unresolved level:error`: active unresolved errors
- `is:unresolved times_seen:>100`: high-volume unresolved issues
- `gh.exception.catalog_service:github/security_alert`: dependabot alerts issues in the github project

### Step 3: Check High-Volume Issues

Sort by frequency to find the noisiest errors, which often indicate systemic problems:

```
search_issues(
  organizationSlug: "github",
  regionUrl: "https://us.sentry.io",
  projectSlugOrId: "deltaforce", # or another project name
  query: "is:unresolved",
  sort: "freq"
)
```

### Step 4: Get Issue Details

Once you've identified a suspicious issue, get the full details including stacktrace:

```
get_sentry_resource(
  organizationSlug: "github",
  regionUrl: "https://us.sentry.io",
  resourceType: "issue",
  resourceId: "DELTAFORCE-1CZR"  # Use the short ID from search results
)
```

### Step 5: Correlate Across Projects

If a problem is identified as spanning multiple projects (e.g., deltaforce updater failures causing dependabot-api state transition issues),
search all projects for the same time window and look for:
- Shared error patterns (network issues affecting both)
- Causal chains (deltaforce subprocess failure → dependabot-api `processed_with_errors` spike)
- Infrastructure issues visible in both (Aqueduct outages, registry downtime)

## Useful Search Patterns

### By Error Level

```
# Critical/fatal errors only
search_issues(..., query: "is:unresolved level:fatal")

# Warnings that might indicate degradation
search_issues(..., query: "is:unresolved level:warning times_seen:>500")
```

### By User Impact

```
# Issues affecting many distinct users (repos)
search_issues(..., query: "is:unresolved times_seen:>1000", sort: "user")
```

## Correlating Sentry with Datadog

When investigating an incident, use this correlation approach:

1. **Datadog** → Identify WHEN the problem started (metric anomaly timestamp)
2. **Sentry** → Search for issues first seen at that timestamp (`firstSeen:>TIMESTAMP`)
3. **Datadog** → Check if the Sentry error's characteristics match metric tags
4. **Sentry** → Get the stacktrace to identify the exact code path
5. **Codebase** → Find the code at that path to understand what changed (check recent deploys)

If you are unsure what metrics could or should relate to a sentry error, prompt the user for guidance or clarification.

## Tips

- **Check "first seen" dates**: A new issue appearing right when metrics degraded is strong evidence of causation
- **Check "last seen" dates**: If an issue is still active ("1 minute ago"), the problem is ongoing
- **Check event counts**: High event counts (1000+) in a short window indicate systemic issues, not one-off flakes
- **Compare projects**: If both projects show new errors at the same time, look for a shared infrastructure cause (network, Aqueduct, registry outage)
- **Deploy correlation**: New issues often correlate with deploys; check the "first seen" timestamp against deploy history
- **Use `sort: "new"`**: When investigating an incident, sorting by newest first shows what changed during the window
- **Use `sort: "freq"`**: When investigating chronic SLO breaches, sorting by frequency shows the biggest contributors
