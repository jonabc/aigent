---
name: datadog-metrics
description: Use when live Datadog metric information would materially help while building, refactoring, or debugging code, or when the user directly asks Copilot to query Datadog metrics.
---

# Datadog Metrics

Use the `datadog` MCP server to retrieve metric metadata or values when live
observability information can materially improve the current task.

## Activation

Use this skill in either situation:

1. While building, refactoring, or debugging code, the agent determines that live
   Datadog metric information would materially help.
2. The user directly asks the agent to retrieve metric information from Datadog.

Do not activate this skill merely because code defines, emits, tests, documents, or
mentions a metric. A proactive query must have a concrete purpose relevant to the
current task.

Use only the `datadog` MCP server for Datadog access. Do not substitute web
searches, direct HTTP API calls, or Datadog CLI commands.

## Query Information

Before querying, identify enough of the following to construct a useful query:

- the question the query must answer;
- the metric name or the terms needed to discover it;
- the relevant timeframe;
- the environment, service, repository, host, region, or other tag scope;
- the grouping needed to compare dimensions;
- the appropriate space and time aggregation;
- whether the result should be a timeseries or scalar; and
- whether metadata, tag discovery, related assets, or metric values are needed.

Ask the user for clarification only when missing information could materially
change the query or its interpretation. Otherwise, choose reasonable defaults and
state them.

## Agent-Proposed Queries

When the agent proposes querying Datadog as part of other work, obtain explicit
user approval before making any Datadog MCP call.

The approval request must state:

- each metric to be queried, or the metric-name search when the exact metric is
  unknown;
- why Datadog information would help the current task;
- what the agent expects to learn;
- the timeframe;
- the tag filters and grouping;
- the aggregation and result shape, when applicable; and
- the Datadog tools or bounded sequence of calls the agent intends to use.

Approval applies only to the described query plan. Obtain renewed approval before
materially changing:

- the metrics or metric search;
- the investigative purpose;
- the timeframe;
- the tag filters or grouping;
- the aggregation; or
- the type or scope of data being retrieved.

Minor syntax corrections required to execute the approved query do not require
another approval.

## Direct User Requests

When the user directly requests a Datadog metric query:

1. Determine the purpose of the request.
2. Determine whether the requested metrics, timeframe, tags, grouping, and
   aggregation will answer that purpose.
3. If the request is sufficiently clear and the planned query is fit for purpose,
   treat the direct request as authorization and run the aligned Datadog MCP calls
   without asking for redundant confirmation.
4. If material ambiguity would affect the result, ask the user to clarify before
   querying.

If a materially different query would answer the user's purpose more effectively,
do not silently substitute it. Explain:

- what would change;
- why the original query may not answer the stated purpose; and
- why the suggested query is better suited.

Obtain explicit confirmation before running the suggested query. This includes
material changes to metrics, timeframe, tag scope, grouping, aggregation, or
investigative purpose.

## Choosing Datadog Tools

Use the smallest set of Datadog MCP calls needed for the purpose:

- Use `search_datadog_metrics` to discover metric names and commonly used tag keys.
- Use `get_datadog_metric_context` to retrieve metric metadata, units, type,
  available tags, tag values, or related assets.
- Use `get_datadog_metric` to retrieve metric values.

Use timeseries output for trends, spikes, regressions, and event correlation. Use
scalar output for summaries, comparisons, current state, or one value per group.
Choose aggregations based on metric semantics rather than convenience, and
distinguish space aggregation from aggregation across the requested time window.

Metric discovery or context calls are Datadog queries and are subject to the same
authorization rules as value queries.

## Reporting Results

Lead with the concise answer to the question. Include only:

- the full Datadog query string when the tool accepts one, or the exact meaningful
  request parameters for structured metric search or context calls;
- the purpose of the query;
- the relevant findings; and
- material limitations.

Omit routine narration and query-construction details unless they are necessary to
understand the answer. Keep the report as concise as possible.

Clearly separate observed Datadog data from inference. Do not present results as
stronger evidence than their timeframe, tags, aggregation, sampling, missing data,
or other data-quality limitations support.

If the results do not answer the purpose and a materially different follow-up query
is needed, follow the applicable approval path before querying again.
