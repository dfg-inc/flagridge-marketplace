---
name: materialize-work-package
description: Materialize the canonical local Work Package into Jira (architect apply).
---

# Materialize Work Package

## Shared Flagridge Runtime

This Skill uses tools from the **Flagridge Runtime** Desktop Extension.

1. If `flagridge_doctor` is not available: stop with `FLAGRIDGE_RUNTIME_UNAVAILABLE`. Tell the user to install or enable the Flagridge Runtime Desktop Extension.
2. Call `flagridge_doctor`.
3. If Jira is not configured: stop with `JIRA_CONFIG_UNAVAILABLE`. Open Claude Desktop → Settings → Extensions → Flagridge Runtime → Settings. Never request the token in chat.

Uses existing local WP identity (e.g. WP-20260914-002). Does not create `wp:PRX-3`.

Allowed tools: common/Jira/project + Architect/WP. Do not start Developer.

Resolve the canonical local Work Package (e.g. WP-20260914-002). Pass it explicitly as `workPackageId` — this is the materialization scope, not a hint. Do not preview without `workPackageId` when the WP is already known.

Call `flagridge_architect_preview` with `epic` and `workPackageId`. Show CREATE/UPDATE/LINK/IGNORED. STOP and wait for human approval.

Then `flagridge_architect_apply` with the same `workPackageId`, `confirmation=YES`, and matching `previewFingerprint`. Do not immediately apply after preview.
