# Форматы файлов репозитория кейсов

`tc.rb` читает только эти форматы. Производные файлы (`_matrix.md`, `_index.md`, `_coverage-report.md`) строит `tc.rb build`. Корень репозитория — `test_cases.root` из `.flagridge/qa.yml`.

## `_requirements.md` (конечная папка функции)

```markdown
# Требования: Заказы: статусы и действия

Владелец: не назначен
Сверено с кодом: 3f2a9c1d07
Пути: app/orders/status_controller.rb, app/orders/statuses_service.rb
Источник: критерии приёмки WP-12, восстановлено из кода

| ID | Код | Требование | Источник | В | Вл | Риск | Оракул | Статус |
|---|---|---|---|---|---|---|---|---|
| REQ-OST-02 | ORD-006 | «Взять в работу» переводит заказ в «В работе» | WP-12 AC-3 | 3 | 3 | 9 | spec | подтверждено |
| REQ-OST-08 | ORD-006 | Порядок карточек в списке | конфликт кода и описания стенда | 2 | 1 | 2 | open | открытый вопрос |
```

- `Пути:` — файлы и глобы кода узла через запятую, от корня проекта; по ним `tc.rb risk` считает исправления, а `tc.rb check` предупреждает, если код изменился после `Сверено с кодом`. Чем уже, тем точнее.
- `Код` — функция из каталога `test_cases.feature_catalog`; если каталога нет, код узла.
- `В` пишет `tc.rb risk`; `Вл` выставляется по правилу `flagridge.qa.risk-and-priority`; `Риск` = В × Вл.
- `Оракул` → `Статус`: `spec`, `confirmed` → «подтверждено»; `observed`, `code-derived` → «не подтверждено»; `open` → «открытый вопрос».

## `TC-<КОД>-<NN>.md` (один кейс)

```markdown
---
id: TC-OST-05
title: "Заказ переводится в «Выполнен» после заполнения результата"
suite: smoke                 # smoke | regression
polarity: positive           # positive | negative
layer: E2E                   # значения из test_cases.layers (по умолчанию E2E | unit | integration | manual)
priority: high               # = максимальный приоритет требований (переписывает tc.rb risk)
requirements: [REQ-OST-04]
role: "admin"
technique: use-case          # use-case | ep | bva | state-transition | decision-table | pairwise | error-guessing
oracle: spec                 # слабейший оракул требований
status: draft                # draft | approved | obsolete
qa_plan: "PRJ-1235"          # необязательно: ID кейса во внешней TMS; "(smoke)", если он в её Smoke
mismatch: ""                 # необязательно: расхождение кейса и кода, найденное при сверке
automation:                  # [] если автотеста нет
  - path: e2e/tests/orders/status.spec.ts
    ref: "PRJ-1235"          # ID из заголовка теста
    example: ""              # точный заголовок прочитанного примера; при ref можно пусто
    status: verified         # verified | partial | file-level
    note: ""                 # для partial: чего не хватает
  - path: spec/orders/status_controller_spec.rb
    ref: ""
    example: "moves the order to done"
    status: verified
    note: ""
---

**Предусловия:** …

**Шаги:**
1. …

**Ожидаемый результат:** …
```

Параметризованный кейс (`pairwise`, `decision-table`) держит таблицу наборов в шагах; каждая строка проверяется одним способом.

Автотест из каталога `layers.e2e.dir` отчёт считает E2E, остальные — unit и integration.

## `_charters.md` (необязательно)

```markdown
| Чартер | SFDPOT | Время | Кто |
|---|---|---|---|
| Исследовать график с длинной историей, чтобы найти наложения подписей | Data, Platform | 60 мин | QA |
```
