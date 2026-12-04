---
id: flagridge.qa.qa-pipeline
title: "Скиллы flagridge-qa: какой брать и в каком порядке"
roles: [qa, developer]
stages: [quality, implement]
severity: mandatory
overridable: true
sourceDoc: flagridge-qa/company/rules/qa-pipeline.md
---

Скиллы ставятся плагином `flagridge-qa` (каталог `plugin/` пакета) и читают проект только через `.flagridge/qa.yml`.

| Задача | Скилл | Чего не делает |
|---|---|---|
| Покрытие модуля: требования, оракул, риск, матрица, кейсы по техникам, Smoke и Regression, отчёт и процент автоматизации | `qa-coverage` | не пишет автотесты |
| Кейсы для одной фичи, тикета или диффа (точечный режим `qa-coverage`) | `qa-cases` | не строит отчёт модуля |
| План автоматизации пачки кейсов: вердикт по каждому, ограничения среды, данные, решения владельца, проекты и фазы | `e2e-plan` | не пишет код |
| Посмотреть экран и данные на стенде до написания теста (только чтение) | `e2e-discovery` | ничего не меняет на стенде |
| E2E с нуля по кейсам со слоем E2E: план → согласие → код | `e2e-author` | не придумывает кейсы |
| E2E под изменения ветки: вёрстка, тексты, новые поля, удалённые функции | `e2e-updater` | не пишет новые экраны |
| Ворота CI: проверка кейсов, линт E2E, Smoke на MR и деплой, Regression по расписанию, уведомления | `ci-wiring` | не пишет тесты |
| Проверить, ловят ли тесты ошибки (mutation testing) | команда `/mutate` | |

**Конвейер один:** `qa-coverage` (или `qa-cases`) → `e2e-plan` (для пачки кейсов; на отдельный экран хватает плана `e2e-author`, перед ним при необходимости `e2e-discovery`) → `e2e-author` → `e2e-updater`, ворота ставит `ci-wiring`. Организация набора, данные, стенд и машинные проверки: `flagridge.qa.e2e-suite-structure`, `flagridge.qa.e2e-test-data`, `flagridge.qa.e2e-environment-and-access`, `flagridge.qa.e2e-enforcement`. Кейсы пишутся только в `test_cases.root`; автотесты отмечаются в поле `automation` своих кейсов; после каждого шага `tc.rb check` зелёный.

**Приёмка рабочего пакета** идёт по `flagridge.qa.wp-acceptance`: критерии приёмки → требования (`spec`) → кейсы → автотесты → прогон → вердикт.

Нет `.flagridge/qa.yml` — первый шаг любого скилла: создать его из шаблона с подтверждением пользователя (`flagridge.qa.qa-config`).
