# Flagridge

The complete Flagridge set. Adding this plugin installs, as dependencies: `flagridge-runtime` (the MCP server), `flagridge-ba`, `flagridge-architect`, `flagridge-developer`, `flagridge-quality`.

Install from the Claude UI: Customize → Plugins → Add → Add marketplace → `dfg-inc/flagridge-marketplace` → Flagridge → Add.
Developers: `claude plugin marketplace add dfg-inc/flagridge-marketplace` then `claude plugin install flagridge@flagridge`.

Claude Desktop Chat uses the separate `flagridge-runtime.mcpb` extension instead. In Claude Desktop (Chat, Cowork and the Code tab) protected actions such as commits, pushes and Jira writes are previewed but not executed: apply them from the Claude Code CLI, whose approval dialog Flagridge uses. See the Flagridge docs on Desktop approvals.
