# flagridge-quality

**QA** plugin, licensed under Apache-2.0 (see LICENSE). Uses `@flagridge/jira` orchestration and `apps/quality-service` for persisted reviews.

**Install:** Claude → Customize → Plugins → Add marketplace → `dfg-inc/flagridge-marketplace` → choose this plugin (or **Flagridge** for the full set); the Runtime is installed with it. Terminal: `/plugin install flagridge-quality --marketplace dfg-inc/flagridge-marketplace`. Claude Desktop **Chat** has no plugin Runtime: install the separate `flagridge-runtime.mcpb`, then upload `claude-plugins/flagridge-quality.zip`.. Call `flagridge_quality_ensure` / `flagridge_quality_review` / `flagridge_quality_apply_preview` / `flagridge_quality_apply` via the shared Runtime MCP. Do not tell the user to run `make quality-up`.

**Claude Code / CI:** `flagridge quality --help` or `make qa`.

Role `qa`, stage `quality`.

```bash
node plugins/quality/tools/session-bootstrap.mjs .
make qa WP=PRX-2 REPO=/path/to/product
```
