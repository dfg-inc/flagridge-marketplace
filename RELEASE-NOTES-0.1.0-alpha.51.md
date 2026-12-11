# Flagridge 0.1.0-alpha.51 — release notes

Bug fixes, resume parity for all roles, and a workflow event log. This is an **alpha pre-release**. Nothing was removed or renamed; everything added is optional. A fuller Russian-language description of alpha.50 and alpha.51 together is in `ANNOUNCEMENT-alpha.50-51.md`.

## What is new

- **`resume-work` skill for Architect, Developer and Quality** (BA already had it). It finds the current Work Item, asks when there are several, reports where work stopped from stored data, states that the previous chat is not restored, and logs the session. The older `resume-*` skills are unchanged.
- **Workflow event log.** Each Work Item has a trace ID (32 hex characters) and each call a `callId`. Events are written locally as hash-chained JSONL at `~/.flagridge/events/<repo key>/<work item>.jsonl`. Read them with the new tool `flagridge_workflow_events`; `flagridge_doctor` reports the log state in `eventLog`. The log is diagnostic and is not evidence for approvals or acceptance.
- **`accept --accepted-by "<name>"`** records the named human in `accepted_by`. Without the flag the behaviour is unchanged (`producedBy` from the evidence). The name is not verified (`personVerified` stays false).

## Fixes

- **`$$` corrupted in applied code changes (Developer).** Change-spec text was used as a JavaScript replacement string, so `$$` became `$` and `$&`, `$1`, `` $` ``, `$'` were expanded. Replacement is now literal and the written file is read back and verified (`edit verification failed for <file>` on mismatch). Files changed by earlier versions that contain `$` should be reviewed.
- **`rules-lint` reported success with zero rules.** It now fails with `no rule files found in <dir> (missing or empty rules directory); nothing was checked`. CI that relied on the silent pass may start failing; check the rules path.
- **`fmt` dropped `source` and `captured_at` from change requests.** Both are now optional fields of the CR schema and keep their position.
- **CRLF canon files failed to parse** ("Unexpected scalar"). Line endings are normalised on read; `fmt` writes LF.
- **Two different plans.** `create-plan` and `validate-plan` now state that the Developer plan is `design/<id>/dev/plan.md`, never `wp/<id>/plan.md`, which is the BA plan approved by `wp approve-plan`.
- **`getting-started` skill frontmatter** in the `flagridge` plugin did not parse (unquoted `: ` in the description; also present in alpha.50). The description is now quoted.
- BA README now says 30 skills in this version.

## Updating

From alpha.50:

```bash
claude plugin marketplace update flagridge
claude plugin update flagridge@flagridge
claude plugin update flagridge-runtime@flagridge
claude plugin update flagridge-ba@flagridge
claude plugin update flagridge-architect@flagridge
claude plugin update flagridge-developer@flagridge
claude plugin update flagridge-quality@flagridge
```

Claude Desktop Chat: install the new `flagridge-runtime.mcpb` and start a new chat. From alpha.49.3 or earlier, first follow the steps in `RELEASE-NOTES-0.1.0-alpha.50.md` (`.praxis` → `.flagridge`, `PRAXIS_*` → `FLAGRIDGE_*`).

## Where it is hosted

GitLab is primary: `https://gl.jetru.by/engineering/ai-tooling/flagridgemarketplace/`. GitHub (`dfg-inc/praxis-*`) is a mirror and is renamed separately.

## Known limitations

- Human identity in approvals is not verified (alpha limitation, see the Core approval threat model). 2 of 40 `approval-security` attacks are not protected.
- Obsolete after the rename and failing: `accept:alpha49-1-compat`, `tool-compat`, and scenario S16 ("upgrade from alpha.48") of `ux-overhaul`. They do not affect the product and should be retired. `ux-browser` is macOS-only.
- On Windows some Core and BA tests fail for environment reasons (symlinks, `C:\` paths, CRLF); the same failures exist at alpha.50.

## Verification

Run in Linux (Docker, Node 22) from committed sources: Core `verify` green (contracts 474/474); BA, Architect, Developer, Quality `verify` green; Runtime tests 358/358, 40/40, 78/78 plus git-delivery, quality, mcpb-runtime, approval-ux, desktop-approval, ux-multirepo (146 checks), prototype-patterns and quality-browser acceptance; marketplace `check:rc`, `check:marketplace`, `check:outputs`, `check:public`; `claude plugin validate` passes for the marketplace and all six plugins.

## Artifacts and checksums

Checksums of the local build. The release is rebuilt by GitLab CI from the tag and bytes may differ; use the checksum of the published file (`release-meta.json`).

| File | SHA-256 | Bytes |
|---|---|---|
| `flagridge-runtime.mcpb` | `3fdc759b30f600a0ccc251451803e4c69cc90abe54ba34fbec066239d10c3cec` | 1204191 |
| `flagridge-ba.zip` | `9b0abd867043ff5caf4d19578c5adca76118461afc3b5d9631de521dae44b60e` | 77640 |
| `flagridge-architect.zip` | `98776ecc82f076aced7e4e5981e3d57124183424e265c144a1d960c404746a08` | 42398 |
| `flagridge-developer.zip` | `5425ef6e661510cdfa0f3b1ad6dd1f67c365bbd84a0abd2a9afcecef99b6048f` | 51586 |
| `flagridge-quality.zip` | `5f301915c278d652ddd7c99f0ae06421b7295e0508255795fa81359858e15bfb` | 44704 |
