# Flagridge Marketplace

The Claude plugin marketplace for Flagridge. This repository only distributes the installable plugins: `.claude-plugin/marketplace.json` and `plugins/`. The Flagridge website and documentation live in the `flagridge-website` repository (flagridge.dfuture.co).

## Install

In Claude: **Customize → Plugins → Add → Add marketplace** → `dfg-inc/flagridge-marketplace` → **Flagridge** → **Add**.

**Flagridge** installs its dependencies automatically: Flagridge Runtime (the local MCP server) and the BA, Architect, Developer and Quality roles. To install one role, add that role alone; it brings the Runtime.

Terminal alternative for developers:

```bash
claude plugin marketplace add dfg-inc/flagridge-marketplace
```

```bash
claude plugin install flagridge@flagridge
```

## Plugins

| Plugin | What it is |
|---|---|
| `flagridge` | The complete set: dependencies on the five plugins below plus a getting-started skill |
| `flagridge-runtime` | Local MCP server (`flagridge_*` tools); installed with any role |
| `flagridge-ba` | Requirements and User Stories (includes the self-contained `bin/flagridge-ba.cjs` validator CLI) |
| `flagridge-architect` | Architecture and decisions |
| `flagridge-developer` | Implementation and Git delivery |
| `flagridge-quality` | Verification and fixes |

## Which client gets what

| Client | Skills | Local Runtime |
|---|---|---|
| Claude Code CLI, Desktop Code, Cowork | yes | yes (the `flagridge-runtime` plugin) |
| Claude Desktop Chat | may be available | **not** from a plugin: install `flagridge-runtime.mcpb` from the flagridge-runtime GitHub Release |
| Claude Web Chat | skills only | none |

A plugin's local MCP server is not automatically a tool in ordinary Chat. There is no remote Flagridge service.

Protected actions (commits, pushes, Jira writes, confirming Stories and decisions, recording review decisions) are approved only in the client's own approval dialog. Claude Desktop shows no usable dialog, so there they are not executed: apply them from the Claude Code CLI in a terminal.

An acceptance in a Work Item (an accepted criterion, a confirmed story or decision, an approved service) counts only when Flagridge recorded it outside the repository after that dialog; one written into the file does not. After updating from an earlier version, accept again in the review what you had accepted. Flagridge never reports an approval as verified by a person.

Release notes: [RELEASE-NOTES-0.1.0-alpha.50.md](RELEASE-NOTES-0.1.0-alpha.50.md), the rename from Praxis to Flagridge (breaking: update every plugin and rename your settings). Earlier: [0.1.0-alpha.49.3](RELEASE-NOTES-0.1.0-alpha.49.3.md), [0.1.0-alpha.49.2](RELEASE-NOTES-0.1.0-alpha.49.2.md), [0.1.0-alpha.49.1](RELEASE-NOTES-0.1.0-alpha.49.1.md), [0.1.0-alpha.49](RELEASE-NOTES-0.1.0-alpha.49.md).

## Maintainers

`plugins/` holds real, installable builds (no symlinks, no links to source repositories): the role plugins are staged from the sibling product repositories together with their generated outputs (BA `canon-graph/dist` and the bundled `bin/flagridge-ba.cjs`, `tools/session-bootstrap.cjs` of every role, the Runtime bundle).

```bash
npm ci
npm run stage              # copy and bundle from the sibling repositories (needs them built)
npm run verify             # manifest consistency, generated outputs, release-candidate tests
```

- `check:marketplace`: manifest, versions, dependencies, a single MCP server, no secrets or developer paths.
- `check:outputs`: every file under `plugins/` is tracked, the BA CLI and every `session-bootstrap.cjs` run with no `node_modules`, the Runtime bundle starts, and every `${CLAUDE_PLUGIN_ROOT}/…` path in a skill resolves.
- The clean-install, dependency and update acceptance (`accept:marketplace-install`) lives in the flagridge-runtime repository because it drives the Runtime over MCP.

Never store tokens in this repository.

## License

Apache License 2.0 (SPDX: `Apache-2.0`). See [LICENSE](LICENSE) and [NOTICE](NOTICE). Plugins that bundle third-party code carry a `THIRD-PARTY-NOTICES.md` with those licences.
