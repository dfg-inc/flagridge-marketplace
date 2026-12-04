---
id: flagridge.qa.smoke-and-regression
title: "Smoke и Regression: ворота сборки и всё остальное"
roles: [qa, developer]
stages: [quality, implement]
severity: mandatory
overridable: true
sourceDoc: flagridge-qa/company/rules/smoke-and-regression.md
---

**Smoke** (`suite: smoke`) — ворота сборки. Кейс попадает в Smoke, только если верны все условия:
1. позитивный (`polarity: positive`), главный путь функции;
2. его падение меняет решение «пускаем сборку дальше или нет»;
3. хотя бы одно его требование с **Влиянием 3** — не «риск high»: стабильный главный путь, который редко ломался, всё равно ворота;
4. не требует данных, которые стенд не строит за один прогон;
5. весь Smoke модуля укладывается в `smoke.budget_minutes` (E2E-кейс ≈ `smoke.e2e_case_seconds`, unit и integration не считаются).

**Regression** (`suite: regression`) — всё остальное, позитивное и негативное. Smoke входит в Regression ссылкой, копий кейсов нет.

Запреты: негативная проверка не идёт в Smoke (`tc.rb check` это ловит); Smoke не раздувается до «всего важного» — поиск, фильтры и печать с высоким риском остаются в Regression.

Если у проекта есть Smoke во внешней TMS, кейсы оттуда помечаются `qa_plan: "<ID> (smoke)"`, и отчёт сравнивает рекомендованный Smoke с ним.
