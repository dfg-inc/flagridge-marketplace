---
name: resume-architecture
description: Resume Architect work from existing design and remote BA readiness.
---

# Resume Architecture

## Shared Flagridge Runtime

This Skill uses tools from the **Flagridge Runtime** Desktop Extension.

1. If `flagridge_doctor` is not available: stop with `FLAGRIDGE_RUNTIME_UNAVAILABLE`. Tell the user to install or enable the Flagridge Runtime Desktop Extension.
2. Call `flagridge_doctor`.
3. If Jira is not configured: stop with `JIRA_CONFIG_UNAVAILABLE`. Open Claude Desktop → Settings → Extensions → Flagridge Runtime → Settings. Never request the token in chat.
4. If `.project` is missing: `flagridge_project_init_preview`, wait for approval, then `flagridge_project_init_apply` with `confirmation=YES`.

Allowed tools: common/Jira/project + Architect/WP. Do not start Developer. Quality unhealthy does not block this Skill.

Call `flagridge_doctor` then `flagridge_work_package_list` / `flagridge_architect_status`. Resolve the canonical local Work Package first and pass that id as `workPackageId` — it is the materialization scope, not a hint. Do not call `flagridge_architect_preview` without `workPackageId` when the canonical WP is already known.

Then `flagridge_architect_preview` with `epic` and `workPackageId`. Show CREATE/UPDATE/LINK/IGNORED and wait for human approval.

Apply only with `flagridge_architect_apply` using the same `workPackageId`, `confirmation=YES`, and matching `previewFingerprint`. Do not immediately apply after preview.
