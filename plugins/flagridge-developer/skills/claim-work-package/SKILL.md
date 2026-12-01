---
name: claim-work-package
description: Claim a Jira Work Package for the current developer. Fails if another actor holds an active claim.
---

# Claim work package

## Shared Flagridge Runtime

This Skill uses tools from the **Flagridge Runtime** Desktop Extension.

1. If `flagridge_doctor` is not available: stop with `FLAGRIDGE_RUNTIME_UNAVAILABLE`. Tell the user to install or enable the Flagridge Runtime Desktop Extension.
2. Call `flagridge_doctor`.
3. If Jira is not configured: stop with `JIRA_CONFIG_UNAVAILABLE`. Open Claude Desktop → Settings → Extensions → Flagridge Runtime → Settings. Never request the token in chat.

Allowed tools: common/Jira/project + WP/Developer. Do not start Quality.

Show current status with `flagridge_developer_status`. Wait for human approval.

Then `flagridge_developer_claim` with `workPackage` and `confirmation=YES`.

Resolves local WP id or Jira key. Discovers available Jira transitions for the issue and posts only a numeric transition id; localized workflow names are supported. Never steal a claim. Force-release requires `flagridge_developer_release` with `confirmation=YES`. Do not claim without approval.
