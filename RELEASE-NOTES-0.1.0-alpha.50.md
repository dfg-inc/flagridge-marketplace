# Flagridge 0.1.0-alpha.50 — release notes

The product is renamed from Praxis to Flagridge. This is an **alpha pre-release** and a **breaking change**: names that users, scripts and settings depend on have changed. There is no automatic migration and no fallback to the old names. The behaviour of the tools is the same as in 0.1.0-alpha.49.3.

## What changed

| Before | After |
|---|---|
| Environment variables `PRAXIS_*` (for example `PRAXIS_JIRA_TOKEN`, `PRAXIS_STATE_HOME`) | `FLAGRIDGE_*` |
| State directory `.praxis/` in a repository, `.praxis-jira/` | `.flagridge/`, `.flagridge-jira/` |
| MCP tools `praxis_*` | `flagridge_*` |
| Command line tools `praxis`, `praxis-ba` | `flagridge`, `flagridge-ba` |
| npm packages `@praxis/*` | `@flagridge/*` |
| Repositories and archives `praxis-*` | `flagridge-*` |

## Updating from 0.1.0-alpha.49.3

1. In each repository where you used Flagridge, rename the state directory: `git mv .praxis .flagridge` (and `.praxis-jira` to `.flagridge-jira`, if it exists).
2. Rename your environment variables and the Runtime settings that you set by hand, from `PRAXIS_*` to `FLAGRIDGE_*`.
3. Update the marketplace and every installed Flagridge plugin, including the Runtime and the roles:

```bash
claude plugin marketplace update flagridge
claude plugin update flagridge@flagridge
claude plugin update flagridge-runtime@flagridge
claude plugin update flagridge-ba@flagridge
claude plugin update flagridge-architect@flagridge
claude plugin update flagridge-developer@flagridge
claude plugin update flagridge-quality@flagridge
```

4. Claude Desktop Chat: install the new `flagridge-runtime.mcpb` and start a new chat; an old chat keeps the old tool list.
5. Prompts, skills and scripts of your own that call `praxis_*` tools or `PRAXIS_*` variables must be changed to the new names.

## Where it is hosted

The repositories are on GitLab: `https://gl.jetru.by/engineering/ai-tooling/flagridgemarketplace/`. Add the marketplace by its git URL: `claude plugin marketplace add https://gl.jetru.by/engineering/ai-tooling/flagridgemarketplace/flagridge-marketplace.git`. The public GitHub repositories are being renamed separately; until they are, their old `praxis-*` addresses stay valid.

## Artifacts and checksums

| File | SHA-256 | Bytes |
|---|---|---|
| `flagridge-runtime.mcpb` | `690b165b9ef00e441a992a024a03b252780ba8414211028dfbebb690319b25d0` | 1201097 |
| `flagridge-ba.zip` | `e66f459d7df8d60861a007b2b0dbaa7629d2d9caf295b7248e94ace2f5de4b93` | 78496 |
| `flagridge-architect.zip` | `b16e6dece770fda4db9d5aff8ad2d03c88b31bf336535d8f1d8471dedf2cc11a` | 40784 |
| `flagridge-developer.zip` | `3e835ec2a42bf08c6aaa65ebe780f0050f00115adb135d83d70930be76435258` | 49985 |
| `flagridge-quality.zip` | `5bbdf211756dda6abfc7ef085183dce79ecaaf6d93352aeb62ab1f9d5b10310c` | 42923 |

These checksums are of the files built in the repositories on 2026-12-02. The `.mcpb` is a ZIP with timestamps, so a rebuild differs byte for byte: always publish the checksum of the file actually released.

Core is packed from `flagridge-core` commit `f50e3f88281382f36d145c86393a3c42f7ed0f51`.
