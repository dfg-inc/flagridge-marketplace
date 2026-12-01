Работаем через Flagridge BA.

Epic:
{{EPIC}}

Repository:
{{REPO}}

Use public CLI only (`flagridge … --json`). If unsure: `flagridge ba --help`.
Doctor, Jira status, BA preview, human confirmation, then `flagridge ba apply --confirm YES --json`.
Do not use Makefile or `jira-workflow.mjs` for normal workflow.
Do not invent Jira writes without approval.
Ignore superseded duplicates except as audit.
Do not start Architect.
