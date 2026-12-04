# flagridge-qa

Самостоятельный пакет QA-фазы Flagridge: тестовая документация, позитивные и негативные тест-кейсы в репозитории проекта, E2E-автотесты, ворота CI и автозапуск наборов. Пакет не привязан ни к одному проекту: всё проектное (пути, команды, стенд, роли, CI, TMS) проект объявляет в `.flagridge/qa.yml`.

## Что делает

| Этап цикла | Чем |
|---|---|
| Требования и оракул: из критериев приёмки рабочего пакета Flagridge, спецификаций или по коду | скилл `qa-coverage` |
| Тестовая документация: кейсы по техникам тест-дизайна, Smoke и Regression, матрица трассировки, отчёт о покрытии | `qa-coverage`, `qa-cases`, `tc.rb` |
| План автоматизации пачки кейсов: вердикты, ограничения среды, решения владельца, проекты запуска, фазы | `e2e-plan` |
| Чтение экрана и данных на стенде до теста, только чтение | `e2e-discovery` |
| E2E-сценарии: с нуля по кейсам и под изменения ветки | `e2e-author`, `e2e-updater` |
| Организация набора, данные, стенд, машинные проверки | правила `e2e-suite-structure`, `e2e-test-data`, `e2e-environment-and-access`, `e2e-enforcement` |
| Пайплайны автозапуска: ворота на MR, Smoke после деплоя, ночная регрессия, уведомления | `ci-wiring` |
| Качество проверок | команда `/mutate` |
| Приёмка рабочего пакета | правило `flagridge.qa.wp-acceptance` |

Кейсы хранятся в репозитории проекта (`test_cases.root`), по одному файлу на кейс, с полями `suite` (smoke / regression), `polarity` (positive / negative), `layer`, `technique`, `oracle`, `priority`, `status` и `automation` (какие автотесты его проверяют). `tc.rb check` держит хранилище в согласованном виде и стоит воротами в CI.

## Состав

```
company/
  rules/          16 правил Flagridge (id flagridge.qa.*): короткие инварианты, ~58 КБ на сессию
  precedents/     6 прецедентов: решения по методике и организации автоматизации с отвергнутыми вариантами
plugin/           плагин Claude Code flagridge-qa
  skills/         qa-coverage (+ scripts/tc.rb, references/templates.md), qa-cases,
                  e2e-plan (+ шаблон плана), e2e-discovery,
                  e2e-author (+ references: порядок работы, шаблоны, приёмы), e2e-updater,
                  ci-wiring (+ образцы GitLab и GitHub),
                  session-start, quality-status, resume-qa, review-work-package, verify-work-package,
                  present-plan, local-workflow (роль Quality из flagridge-quality 0.1.0-alpha.50;
                  вызывают инструменты Runtime flagridge_*, файлы tools/ и prompts/ остались в marketplace)
  commands/       mutate
  templates/      qa.yml: шаблон конфига проекта
.claude-plugin/   локальный marketplace для установки плагина
examples/         заполненный пример конфига (Rails + Playwright на общем стенде)
tools/check.rb    проверка пакета: формат правил, ссылки, проектные слова, вес, синтаксис
```

| Правило | qa | developer |
|---|---|---|
| `qa-config`, `test-strategy`, `test-case-repository`, `test-oracle`, `test-design-techniques`, `smoke-and-regression`, `automation-verification`, `e2e-principles`, `e2e-suite-structure`, `e2e-test-data`, `e2e-environment-and-access`, `e2e-enforcement`, `ci-gates`, `qa-pipeline` | да | да |
| `risk-and-priority`, `wp-acceptance` | да | нет |

Все правила, кроме `qa-config`, `overridable: true`: проект переопределяет их своим датасетом уровня `product/` или `service/` с тем же `id`.

## Подключение к проекту

1. **Правила.** В `.project` проекта:

   ```yaml
   knowledge:
     path: /path/to/flagridge-qa      # или каталог, куда пакет скопирован
     ref: main
   ```

   Если у компании уже есть датасет, скопируйте `company/rules` и `company/precedents` в его `company/`. Проверка:

   ```bash
   node ~/.claude/plugins/cache/flagridge/flagridge-quality/<версия>/tools/session-bootstrap.cjs /path/to/project
   # ожидается: knowledge rules loaded: 16 (developer: 14)
   ```

2. **Скиллы.**

   ```
   /plugin marketplace add /path/to/flagridge-qa
   /plugin install flagridge-qa@flagridge-qa-local
   ```

3. **Конфиг.** `.flagridge/qa.yml` в корне проекта из `plugin/templates/qa.yml`. Любой скилл пакета без конфига первым делом предложит создать его и покажет значения на подтверждение.

4. **Ворота.** `/ci-wiring` вписывает в CI проверку кейсов, линт E2E, Smoke и регрессию.

## tc.rb

Только стандартная библиотека Ruby, запуск из корня проекта:

```bash
ruby <plugin>/skills/qa-coverage/scripts/tc.rb build            # матрицы, индексы, отчёты
ruby <plugin>/skills/qa-coverage/scripts/tc.rb check            # ворота: формат, трассировка, оракул, приоритет, Smoke, ссылки на автотесты
ruby <plugin>/skills/qa-coverage/scripts/tc.rb risk <модуль>    # вероятность по истории исправлений
```

Корень берётся из `test_cases.root`, допустимые слои — из `test_cases.layers`, каталог E2E, шаблон исправлений, окно риска и бюджет Smoke — из конфига. Производные файлы не зависят от HEAD, поэтому `check` можно ставить в CI; изменение кода узла после сверки даёт предупреждение.

## Разработка пакета

```bash
ruby tools/check.rb
```

Перед коммитом проверка должна быть зелёной. Слово конкретного проекта в пакете — ошибка: список в `tools/banned-words.txt`, туда же добавляется каждый новый пилотный проект. Новое правило — короткий инвариант; подробности и примеры идут в `references/` скилла, который их применяет, а не в правило: правила Flagridge грузит целиком в каждую сессию.

## Ограничения

- Flagridge загружает правила по роли и стадии, а не по файлу: поле путей правила не используется.
- Синхронизации с внешней TMS (Qase, TestRail) пока нет: ID кейса в TMS хранится в поле `qa_plan`, импорт и экспорт — следующий скилл.
- Скиллы проверены на одном пилотном проекте (Rails, RSpec, Playwright, GitLab). Для других стеков образцы CI и `/mutate` дают направление, но команды берутся из конфига проекта.
