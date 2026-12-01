#!/usr/bin/env node
console.error(
  "qa-verify.mjs no longer writes Jira. Use `flagridge quality review` then `flagridge quality apply-preview` / `flagridge quality apply`.",
);
process.stdout.write(
  `${JSON.stringify({
    ok: false,
    command: "qa-verify",
    code: "INVALID_INPUT",
    errors: [
      "Deprecated: Quality Review does not mutate Jira. Use flagridge quality review / apply-preview / apply.",
    ],
  })}\n`,
);
process.exit(2);
