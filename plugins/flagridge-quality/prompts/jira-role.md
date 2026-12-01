Работаем через Flagridge Quality.

Work Package:
{{WP}}

Repository:
{{REPO}}

Use `flagridge quality ensure --json` then `flagridge quality review --wp {{WP}} --json`.
Review does not write Jira. Then `flagridge quality apply-preview --wp {{WP}} --json`.
Apply only with `--confirm YES --fingerprint` from that preview.
If unsure: `flagridge quality --help`.
Canonical tickets only. Blocking bugs use resolved bug type id, not a display name.
