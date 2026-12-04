# GitLab CI: образцы джобов ворот

Подставь значения из `.flagridge/qa.yml`. Пути и команды ниже — заглушки.

```yaml
lint:test-cases:
  stage: test
  image: ruby:3.3-alpine
  before_script: [apk add --no-cache git]
  script:
    - ruby .claude/skills/qa-coverage/scripts/tc.rb check   # путь к tc.rb в проекте или установленном плагине
  rules:
    - changes: ["docs/test-cases/**/*", "e2e/tests/**/*", "app/**/*", "spec/**/*"]

lint:e2e:
  stage: test
  script: ["npm ci", "npm run e2e:lint"]                     # layers.e2e.lint
  rules:
    - changes: ["e2e/**/*", "package.json", "package-lock.json"]

e2e:smoke:
  stage: e2e
  needs: []
  resource_group: e2e                                         # один прогон на общем стенде
  timeout: 60m
  script: ["npm ci", "npx playwright test --grep @smoke"]     # фильтр Smoke из кейсов suite: smoke
  after_script: ["./ci/notify-e2e || true"]                   # ci.notify, никогда не роняет джоб
  artifacts:
    when: always
    paths: [e2e/playwright-report/, e2e/test-results/]
    reports: { junit: e2e/test-results/junit.xml }
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
      allow_failure: true                                     # убрать после перевода в ворота

e2e:smoke:after-deploy:
  extends: e2e:smoke
  needs: ["deploy:staging"]                                   # ci.deploy_job
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

e2e:regression:
  extends: e2e:smoke
  timeout: 120m
  script: ["npm ci", "npx playwright test"]                   # layers.e2e.all
  rules:
    - if: $CI_PIPELINE_SOURCE == "schedule"
    - when: manual
      allow_failure: true
```

Лимит набора: передай число тестов (`--list`) в переменную и вычисли `globalTimeout` = база + тесты × время на тест ÷ воркеры; он должен кончаться раньше `timeout` джоба.
