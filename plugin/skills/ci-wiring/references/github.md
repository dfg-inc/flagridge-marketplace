# GitHub Actions: образцы джобов ворот

Подставь значения из `.flagridge/qa.yml`. Пути и команды ниже — заглушки.

```yaml
name: qa-gates
on:
  pull_request:
  push: { branches: [main] }          # project.main_branch
  schedule: [{ cron: "0 2 * * *" }]   # ночная регрессия
  workflow_dispatch:

concurrency:
  group: e2e-shared-env                # один прогон на общем стенде
  cancel-in-progress: false

jobs:
  test-cases:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }       # tc.rb check сверяет «Сверено с кодом» по истории
      - uses: ruby/setup-ruby@v1
        with: { ruby-version: "3.3" }
      - run: ruby .claude/skills/qa-coverage/scripts/tc.rb check

  e2e-lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: npm ci && npm run e2e:lint            # layers.e2e.lint

  e2e-smoke:
    if: github.event_name != 'schedule'
    runs-on: ubuntu-latest
    timeout-minutes: 60
    continue-on-error: true                        # убрать после перевода в ворота
    steps:
      - uses: actions/checkout@v4
      - run: npm ci && npx playwright install --with-deps chromium
      - run: npx playwright test --grep @smoke
        env: { BASE_URL: "${{ vars.E2E_BASE_URL }}" }   # environment.base_url_env
      - if: always()
        uses: actions/upload-artifact@v4
        with: { name: e2e-report, path: "e2e/playwright-report/" }

  e2e-regression:
    if: github.event_name == 'schedule' || github.event_name == 'workflow_dispatch'
    runs-on: ubuntu-latest
    timeout-minutes: 120
    steps:
      - uses: actions/checkout@v4
      - run: npm ci && npx playwright install --with-deps chromium
      - run: npx playwright test                    # layers.e2e.all
```
