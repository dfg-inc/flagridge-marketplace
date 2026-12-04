#!/usr/bin/env ruby
# frozen_string_literal: true

# flagridge-qa: репозиторий тест-кейсов (формат см. ../references/templates.md). Запускается из корня проекта.
#   ruby tc.rb build [root] [module ...]                 _matrix.md, _index.md, <module>/_coverage-report.md
#   ruby tc.rb check [root] [module ...]                 формат, ссылки, оракул, приоритет, пути автотестов, Smoke, свежесть
#   ruby tc.rb risk  [root] <module> [--since=YYYY-MM-DD] вероятность по истории исправлений (терцили внутри модуля),
#                                                          переписывает В/Риск в _requirements.md и priority в кейсах
# root по умолчанию test_cases.root из .flagridge/qa.yml (или --config=PATH). Без конфига работают значения по умолчанию.
# Источник истины: _requirements.md и TC-*.md. Производные файлы руками не правятся. Только стандартная библиотека Ruby.

require "yaml"
require "date"

Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

ENUMS = {
  "suite" => %w[smoke regression],
  "polarity" => %w[positive negative],
  "layer" => [], # из test_cases.layers конфига, см. ниже
  "priority" => %w[high medium low],
  "technique" => %w[use-case ep bva state-transition decision-table pairwise error-guessing],
  "oracle" => %w[spec confirmed observed code-derived open],
  "status" => %w[draft approved obsolete],
}.freeze
ORACLE_RANK = {"open" => 0, "code-derived" => 1, "observed" => 2, "confirmed" => 3, "spec" => 4}.freeze
AUTO_STATUSES = %w[verified partial file-level].freeze
REQ_STATUSES = ["подтверждено", "не подтверждено", "открытый вопрос"].freeze
PRIO_ORDER = {"high" => 3, "medium" => 2, "low" => 1}.freeze

config_arg = ARGV.find { |a| a.start_with?("--config=") }&.split("=", 2)&.last
CONFIG_PATH = config_arg || ".flagridge/qa.yml"
abort "tc.rb: конфиг не найден: #{CONFIG_PATH}" if config_arg && !File.file?(CONFIG_PATH)
CONFIG = File.file?(CONFIG_PATH) ? (YAML.safe_load(File.read(CONFIG_PATH)) || {}) : {}

def setting(*keys, default:)
  value = CONFIG.dig(*keys)
  value.nil? ? default : value
end

FIX_RE = setting("risk", "fix_pattern", default: "(^|[^a-z])(fix|bug|hotfix)|исправ|почин")
RISK_MONTHS = setting("risk", "window_months", default: 12).to_i
E2E_SECONDS = setting("smoke", "e2e_case_seconds", default: 30).to_i
SMOKE_BUDGET_MIN = setting("smoke", "budget_minutes", default: 10).to_f
E2E_DIR = "#{setting('layers', 'e2e', 'dir', default: 'e2e').to_s.chomp('/')}/"
ENUMS["layer"].replace(Array(setting("test_cases", "layers", default: %w[E2E unit integration manual])))

def band(risk) = risk >= 6 ? "high" : (risk >= 3 ? "medium" : "low")
def pct(part, whole) = whole.zero? ? "—" : "#{(100.0 * part / whole).round}%"

Req = Struct.new(:id, :code, :text, :source, :l, :i, :risk, :oracle, :status, :line, keyword_init: true)

class Leaf
  attr_reader :dir, :meta, :reqs, :cases, :errors, :legacy

  def initialize(dir)
    @dir = dir
    @errors = []
    @meta = {}
    @reqs = []
    @legacy = false
    parse_requirements
    @cases = Dir[File.join(dir, "TC-*.md")].sort.filter_map { |path| parse_case(path) }
  end

  def title = @meta["title"] || File.basename(dir)
  def paths = (@meta["Пути"] || "").split(",").map(&:strip).reject(&:empty?)
  def live_cases = @cases.reject { |c| c["status"] == "obsolete" }
  def req(id) = @reqs.find { |r| r.id == id }
  def cases_for(req) = live_cases.select { |c| Array(c["requirements"]).include?(req.id) }

  private

  def parse_requirements
    path = File.join(dir, "_requirements.md")
    File.readlines(path, chomp: true).each_with_index do |line, idx|
      if (m = line.match(/\A# Требования: (.+)\z/))
        @meta["title"] = m[1]
      elsif (m = line.match(/\A(Функции описи|Функции|Владелец|Сверено с кодом|Источник|Пути): (.*)\z/))
        @meta[m[1]] = m[2].strip
      elsif line.start_with?("| REQ-")
        cells = line.split("|").map(&:strip)[1..]
        if cells.size < 9
          @legacy = true
          next
        end
        @reqs << Req.new(id: cells[0], code: cells[1], text: cells[2], source: cells[3], l: cells[4].to_i, i: cells[5].to_i,
          risk: cells[6].to_i, oracle: cells[7], status: cells[8], line: idx)
      end
    end
  end

  def parse_case(path)
    text = File.read(path)
    fm = text[/\A---\n(.*?)\n---/m, 1]
    return (@errors << "#{path}: нет фронтматтера") && nil unless fm

    data = YAML.safe_load(fm) || {}
    data["_path"] = path
    auto = data["automation"]
    if auto.is_a?(String)
      @legacy = true
      auto = auto == "none" ? [] : auto.split("; ").map { |p| {"path" => p.split(" (").first.strip, "status" => "file-level", "legacy" => true} }
    end
    data["automation"] = Array(auto)
    data
  rescue Psych::Exception => e
    @errors << "#{path}: YAML: #{e.message}"
    nil
  end
end

class Repo
  attr_reader :root, :leaves

  def initialize(root, modules)
    @root = root.chomp("/")
    @modules = modules
    @leaves = Dir[File.join(@root, "**", "_requirements.md")].sort.map { |p| Leaf.new(File.dirname(p)) }
  end

  def all_modules = @leaves.map { |l| rel(l.dir).split("/").first }.uniq.sort
  def module_names = @modules.empty? ? all_modules : all_modules & @modules
  def leaves_of(prefix) = @leaves.select { |l| rel(l.dir) == prefix || rel(l.dir).start_with?("#{prefix}/") }
  def rel(path) = path.sub("#{@root}/", "")
end

def verified?(c) = c["automation"].any? { |a| a["status"] == "verified" }
def partial?(c) = !verified?(c) && c["automation"].any? { |a| a["status"] == "partial" }
def file_level?(c) = !verified?(c) && !partial?(c) && c["automation"].any?
# E2E — автотест в каталоге layers.e2e.dir, UI — всё остальное (unit и integration)
def layers_of(c) = c["automation"].select { |a| a["status"] == "verified" }.map { |a| a["path"].start_with?(E2E_DIR) ? "E2E" : "UI" }.uniq

# ------------------------------------------------------------------ derived files

def matrix_md(leaf)
  lines = ["# Матрица покрытия: #{leaf.title}", "",
    "Строится `tc.rb build`. Прямая трассировка: требование → кейсы. Обратная: кейсы без требования внизу.", "",
    "| Требование | Код | Риск | Приоритет | Оракул | Кейсы | Набор | Техники | Автотест |", "|---|---|---|---|---|---|---|---|---|"]
  leaf.reqs.each do |r|
    cs = leaf.cases_for(r)
    if cs.empty?
      lines << "| #{r.id} | #{r.code} | #{r.risk} | #{band(r.risk)} | #{r.oracle} | — | — | — | #{r.oracle == 'open' ? 'открытый вопрос' : '**пробел покрытия**'} |"
      next
    end
    v = cs.count { |c| verified?(c) }
    auto = v == cs.size ? "все (#{v}/#{cs.size})" : (v.positive? ? "часть (#{v}/#{cs.size})" : "нет")
    suites = cs.any? { |c| c["suite"] == "smoke" } ? "Smoke + Regression" : "Regression"
    lines << "| #{r.id} | #{r.code} | #{r.risk} | #{band(r.risk)} | #{r.oracle} | #{cs.map { |c| c['id'] }.join(', ')} | #{suites} | #{cs.map { |c| c['technique'] }.uniq.join(', ')} | #{auto} |"
  end
  orphans = leaf.live_cases.select { |c| Array(c["requirements"]).empty? }
  with_cases = leaf.reqs.count { |r| leaf.cases_for(r).any? }
  with_v = leaf.reqs.count { |r| leaf.cases_for(r).any? { |c| verified?(c) } }
  lines += ["", "Итого: требований #{leaf.reqs.size}, с кейсами #{with_cases}, с проверенным автотестом #{with_v}, открытых вопросов #{leaf.reqs.count { |r| r.oracle == 'open' }}.",
    "Кейсы без требования: #{orphans.empty? ? 'нет' : orphans.map { |c| c['id'] }.join(', ')}."]
  "#{lines.join("\n")}\n"
end

def index_md(repo, dir_rel, title)
  depth = dir_rel.empty? ? 0 : dir_rel.split("/").size
  scope = dir_rel.empty? ? repo.leaves : repo.leaves_of(dir_rel)
  kids = scope.map { |l| repo.rel(l.dir).split("/")[depth] }.compact.uniq.sort
  rows = ["| Узел | Кейсов | Smoke | Негативных | С проверенным автотестом | Требований | Высокого риска с автотестом | Открытых вопросов |",
    "|---|---|---|---|---|---|---|---|"]
  kids.each do |k|
    child = dir_rel.empty? ? k : "#{dir_rel}/#{k}"
    ls = repo.leaves_of(child)
    name = (ls.size == 1 && repo.rel(ls.first.dir) == child) ? ls.first.title : k
    if ls.any?(&:legacy) || ls.sum { |lf| lf.reqs.size }.zero?
      rows << "| [#{name}](./#{k}/) | старый формат: цифры не считаются, перегенерировать | | | | | | |"
      next
    end
    cs = ls.flat_map(&:live_cases)
    v = cs.count { |c| verified?(c) }
    reqs = ls.flat_map { |lf| lf.reqs.map { |r| [lf, r] } }
    high = reqs.select { |_, r| band(r.risk) == "high" }
    high_v = high.count { |lf, r| lf.cases_for(r).any? { |c| verified?(c) } }
    rows << "| [#{name}](./#{k}/) | #{cs.size} | #{cs.count { |c| c['suite'] == 'smoke' }} | #{cs.count { |c| c['polarity'] == 'negative' }} | #{v} (#{pct(v, cs.size)}) | #{reqs.size} | #{high_v} из #{high.size} | #{reqs.count { |_, r| r.oracle == 'open' }} |"
  end
  extra = depth == 1 ? "\n[Отчёт о покрытии](./_coverage-report.md)\n" : ""
  "# #{title}\n\nСтроится `tc.rb build`.\n\n#{rows.join("\n")}\n#{extra}"
end

def row(label, cs)
  t = cs.size
  v = cs.count { |c| verified?(c) }
  pa = cs.count { |c| partial?(c) }
  fl = cs.count { |c| file_level?(c) }
  "| #{label} | #{t} | #{v} (#{pct(v, t)}) | #{cs.count { |c| layers_of(c).include?('E2E') }} | #{cs.count { |c| layers_of(c).include?('UI') }} | #{pa} | #{fl} | #{t - v - pa - fl} |"
end

HDR = "| Срез | Кейсов | Проверенный автотест | E2E | Unit и integration | Частично | Только файл | Без автотеста |"
SEP = "|---|---|---|---|---|---|---|---|"

def report_md(repo, mod)
  leaves = repo.leaves_of(mod)
  cs = leaves.flat_map(&:live_cases)
  reqs = leaves.flat_map { |lf| lf.reqs.map { |r| [lf, r] } }
  covered = ->(lf, r) { lf.cases_for(r).any? { |c| verified?(c) } }
  high = reqs.select { |_, r| band(r.risk) == "high" }
  high_v = high.count { |lf, r| covered.(lf, r) }
  l = []
  l << "# Отчёт о тестовом покрытии: #{mod}" << ""
  l << "Строится `tc.rb build` из `_requirements.md` и `TC-*.md`; цифры руками не правятся. Отчёт зависит только от этих файлов, не от HEAD: `tc.rb check` в CI сравнивает его с пересобранным." << ""
  l << "Три метрики считаются раздельно: **трассировка** (у требования есть кейс), **автоматизация** (у кейса есть автотест со статусом `verified`, то есть прочитанный пример проверяет исход кейса), **качество проверок** (mutation score, покрытие кода) этим отчётом не измеряется. Автотест защищает от регрессии; что поведение задумано, показывает только оракул `spec` или `confirmed`." << ""
  l << "## 0. Главное" << ""
  l << "| Метрика | Значение |" << "|---|---|"
  l << "| Требований высокого риска с проверенным автотестом | #{high_v} из #{high.size} (#{pct(high_v, high.size)}) |"
  l << "| Требований с проверенным автотестом | #{reqs.count { |lf, r| covered.(lf, r) }} из #{reqs.size} (#{pct(reqs.count { |lf, r| covered.(lf, r) }, reqs.size)}) |"
  l << "| Кейсов с проверенным автотестом (справочно, зависит от глубины проектирования) | #{cs.count { |c| verified?(c) }} из #{cs.size} (#{pct(cs.count { |c| verified?(c) }, cs.size)}) |"
  l << "| Требований с ожиданием от владельца (`spec`, `confirmed`) | #{reqs.count { |_, r| ORACLE_RANK[r.oracle].to_i >= 3 }} из #{reqs.size} |"
  l << "| Кейсов, где автотест закрепляет неподтверждённое поведение | #{cs.count { |c| verified?(c) && ORACLE_RANK[c['oracle']].to_i <= 2 }} |"
  l << "| Расхождений кейса с кодом | #{cs.count { |c| c['mismatch'].to_s != '' }} |"
  l << ""
  l << "## 1. Кейсы" << "" << HDR << SEP
  l << row("**Все**", cs)
  %w[smoke regression].each { |s| l << row("suite: #{s}", cs.select { |c| c["suite"] == s }) }
  %w[positive negative].each { |s| l << row("polarity: #{s}", cs.select { |c| c["polarity"] == s }) }
  %w[high medium low].each { |s| l << row("priority: #{s}", cs.select { |c| c["priority"] == s }) }
  ENUMS["layer"].each { |s| sel = cs.select { |c| c["layer"] == s }; l << row("layer: #{s}", sel) unless sel.empty? }
  ENUMS["technique"].each { |s| sel = cs.select { |c| c["technique"] == s }; l << row("technique: #{s}", sel) unless sel.empty? }
  ENUMS["oracle"].each { |s| sel = cs.select { |c| c["oracle"] == s }; l << row("oracle: #{s}", sel) unless sel.empty? }
  l << ""
  l << "## 2. Риск" << ""
  l << "| В \\ Вл | 1 | 2 | 3 |" << "|---|---|---|---|"
  3.downto(1) { |lv| l << "| #{lv} | #{(1..3).map { |iv| reqs.count { |_, r| r.l == lv && r.i == iv } }.join(' | ')} |" }
  l << ""
  l << "Требований: high #{reqs.count { |_, r| band(r.risk) == 'high' }}, medium #{reqs.count { |_, r| band(r.risk) == 'medium' }}, low #{reqs.count { |_, r| band(r.risk) == 'low' }}."
  l << ""
  l << "## 3. По функциям описи" << ""
  l << "| Код | Требований | Высокого риска | Высокого риска с автотестом | Кейсов | Кейсов с автотестом | E2E | Unit и integration |" << "|---|---|---|---|---|---|---|---|"
  reqs.map { |_, r| r.code }.uniq.sort.each do |code|
    rs = reqs.select { |_, r| r.code == code }
    ccs = rs.flat_map { |lf, r| lf.cases_for(r) }.uniq { |c| c["id"] }
    hi = rs.select { |_, r| band(r.risk) == "high" }
    l << "| #{code} | #{rs.size} | #{hi.size} | #{hi.count { |lf, r| covered.(lf, r) }} | #{ccs.size} | #{ccs.count { |c| verified?(c) }} (#{pct(ccs.count { |c| verified?(c) }, ccs.size)}) | #{ccs.count { |c| layers_of(c).include?('E2E') }} | #{ccs.count { |c| layers_of(c).include?('UI') }} |"
  end
  l << ""
  l << "## 4. По узлам" << "" << HDR.sub("Срез", "Узел") << SEP
  leaves.each { |lf| l << row("[#{lf.title}](./#{repo.rel(lf.dir).sub("#{mod}/", '')}/)", lf.live_cases) }
  l << ""
  smoke = cs.select { |c| c["suite"] == "smoke" }
  e2e_smoke = smoke.count { |c| c["layer"] == "E2E" }
  l << "## 5. Smoke" << ""
  l << "Рекомендованный Smoke: #{smoke.size} кейсов, проверенный автотест у #{smoke.count { |c| verified?(c) }}; E2E-часть #{e2e_smoke} × #{E2E_SECONDS} с ≈ #{(e2e_smoke * E2E_SECONDS / 60.0).round(1)} мин." << ""
  l << "| ID | Кейс | Автотест | В Smoke внешней TMS |" << "|---|---|---|---|"
  smoke.each do |c|
    auto = verified?(c) ? c["automation"].select { |a| a["status"] == "verified" }.map { |a| [a["path"], a["ref"]].reject { |x| x.to_s.empty? }.join(" ") }.join("; ") : (c["automation"].empty? ? "нет" : "не проверен")
    l << "| #{c['id']} | #{c['title']} | #{auto} | #{c['qa_plan'].to_s.include?('(smoke)') ? 'да' : 'нет'} |"
  end
  l << ""
  qa_out = cs.select { |c| c["qa_plan"].to_s.include?("(smoke)") && c["suite"] != "smoke" }
  l << "### 5.1 В Smoke внешней TMS, но не в рекомендованном" << ""
  l << (qa_out.empty? ? "Нет." : qa_out.map { |c| "- #{c['id']} #{c['title']} (#{c['qa_plan']}, priority #{c['priority']})" }.join("\n")) << ""
  out = cs.select { |c| c["suite"] != "smoke" && layers_of(c).include?("E2E") }
  l << "### 5.2 Автоматизированы в E2E, но не в Smoke" << ""
  l << "#{out.size} кейсов (позитивных #{out.count { |c| c['polarity'] == 'positive' }}, негативных #{out.count { |c| c['polarity'] == 'negative' }})." << ""
  l << "| ID | Кейс | Почему не Smoke |" << "|---|---|---|"
  out.each do |c|
    lf = leaves.find { |x| x.live_cases.include?(c) }
    imp = Array(c["requirements"]).filter_map { |id| lf.req(id) }.map(&:i).max
    why = c["polarity"] == "negative" ? "негативный" : (imp.to_i < 3 ? "влияние #{imp}: не ворота сборки" : "вариант главного пути, главный путь уже в Smoke")
    l << "| #{c['id']} | #{c['title']} | #{why} |"
  end
  l << ""
  l << "## 6. Пробелы и риски" << ""
  l << "### 6.1 Требования высокого риска без проверенного автотеста" << ""
  l << "| Требование | Код | Риск | Оракул | Кейсы |" << "|---|---|---|---|---|"
  high.reject { |lf, r| covered.(lf, r) }.each { |lf, r| l << "| #{r.id} #{r.text[0, 90]} | #{r.code} | #{r.risk} | #{r.oracle} | #{lf.cases_for(r).map { |c| c['id'] }.join(', ')} |" }
  l << ""
  pinned = cs.select { |c| verified?(c) && %w[code-derived open].include?(c["oracle"]) }
  l << "### 6.2 Автотест закрепляет поведение, восстановленное из кода или под вопросом" << ""
  l << "#{pinned.size} кейсов: тест защитит от изменения поведения, но не доказывает, что поведение задумано. Подтвердить у владельца в первую очередь кейсы приоритета high (#{pinned.count { |c| c['priority'] == 'high' }}) и кейсы с открытым вопросом (#{pinned.count { |c| c['oracle'] == 'open' }}: #{pinned.select { |c| c['oracle'] == 'open' }.map { |c| c['id'] }.join(', ')})." << ""
  pinned.select { |c| c["priority"] == "high" }.first(40).each { |c| l << "- #{c['id']} #{c['title']}" }
  l << "- … и ещё #{pinned.count { |c| c['priority'] == 'high' } - 40}" if pinned.count { |c| c["priority"] == "high" } > 40
  l << ""
  mm = cs.reject { |c| c["mismatch"].to_s.empty? }
  l << "### 6.3 Расхождения кейса и кода" << ""
  l << (mm.empty? ? "Нет." : mm.map { |c| "- #{c['id']} #{c['title']}: #{c['mismatch']}" }.join("\n")) << ""
  opn = reqs.select { |_, r| r.oracle == "open" }
  l << "### 6.4 Открытые вопросы" << ""
  l << (opn.empty? ? "Нет." : opn.map { |_, r| "- #{r.id}: #{r.text}" }.join("\n")) << ""
  l << "## 7. Свежесть" << ""
  l << "Коммит, на котором узел сверен с кодом. Изменился ли код узла после сверки, показывает `tc.rb check` (предупреждение)." << ""
  leaves.group_by { |lf| lf.meta["Сверено с кодом"] || "не указан" }.sort.each do |commit, lfs|
    l << "- `#{commit}`: #{lfs.map { |lf| repo.rel(lf.dir).sub("#{mod}/", '') }.join(', ')}"
  end
  "#{l.join("\n")}\n"
end

def derived_files(repo)
  files = {}
  repo.module_names.each do |mod|
    leaves = repo.leaves_of(mod)
    next if leaves.any?(&:legacy)

    leaves.each { |lf| files[File.join(lf.dir, "_matrix.md")] = matrix_md(lf) }
    files[File.join(repo.root, mod, "_coverage-report.md")] = report_md(repo, mod)
    leaves.flat_map { |lf| parts = repo.rel(lf.dir).split("/"); (1...parts.size).map { |n| parts[0, n].join("/") } }.uniq.each do |d|
      files[File.join(repo.root, d, "_index.md")] = index_md(repo, d, d.split("/").last)
    end
  end
  files[File.join(repo.root, "_index.md")] = index_md(repo, "", "Репозиторий тест-кейсов")
  files
end

# ------------------------------------------------------------------ check

# Число коммитов, менявших «Пути» узла после «Сверено с кодом». nil, если коммита нет в клоне (CI с неглубокой историей).
def changed_since_review(leaf)
  commit = leaf.meta["Сверено с кодом"].to_s[/\A\h{7,40}\z/]
  return nil unless commit && system("git", "cat-file", "-e", "#{commit}^{commit}", err: File::NULL)

  paths = leaf.paths.flat_map { |p| Dir.glob(p) }
  return 0 if paths.empty?

  IO.popen(["git", "rev-list", "--count", "#{commit}..HEAD", "--", *paths], err: File::NULL, &:read).to_i
end

def check(repo)
  errors = []
  warnings = []
  ids = Hash.new { |h, k| h[k] = [] }
  repo.module_names.each do |mod|
    repo.leaves_of(mod).each do |lf|
      errors.concat(lf.errors)
      if lf.legacy
        errors << "#{lf.dir}: старый формат (требования не в 9 колонок или automation строкой), перегенерировать"
        next
      end
      errors << "#{lf.dir}: нет «Сверено с кодом»" unless lf.meta["Сверено с кодом"]
      errors << "#{lf.dir}: нет «Пути» (нужны для tc.rb risk)" if lf.paths.empty?
      lf.paths.each { |p| errors << "#{lf.dir}: путь из «Пути» не найден: #{p}" if Dir.glob(p).empty? }
      changed = changed_since_review(lf)
      warnings << "#{repo.rel(lf.dir)}: код узла изменился после сверки (#{changed} коммитов с #{lf.meta['Сверено с кодом']}), пройди режим «обновление под ветку»" if changed.to_i.positive?
      lf.reqs.each do |r|
        errors << "#{r.id}: нет кода описи" if r.code.to_s.empty? || r.code == "—"
        errors << "#{r.id}: риск #{r.risk} ≠ #{r.l}×#{r.i}" unless r.risk == r.l * r.i && (1..3).cover?(r.l) && (1..3).cover?(r.i)
        errors << "#{r.id}: оракул «#{r.oracle}»" unless ORACLE_RANK.key?(r.oracle)
        errors << "#{r.id}: статус «#{r.status}»" unless REQ_STATUSES.include?(r.status)
        expected_status = if r.oracle == "open" then "открытый вопрос"
        elsif ORACLE_RANK[r.oracle].to_i >= 3 then "подтверждено"
        else "не подтверждено"
        end
        errors << "#{r.id}: оракул #{r.oracle} требует статус «#{expected_status}»" if ORACLE_RANK.key?(r.oracle) && r.status != expected_status
        errors << "#{r.id}: пробел покрытия (нет кейса)" if r.oracle != "open" && lf.cases_for(r).empty?
      end
      lf.cases.each do |c|
        path = c["_path"]
        ids[c["id"]] << path
        errors << "#{path}: id не совпадает с именем файла" unless File.basename(path, ".md") == c["id"]
        ENUMS.each { |key, allowed| errors << "#{path}: #{key}=«#{c[key]}»" unless allowed.include?(c[key].to_s) }
        %w[title role].each { |k| errors << "#{path}: нет #{k}" if c[k].to_s.empty? }
        refs = Array(c["requirements"])
        rs = refs.filter_map { |id| lf.req(id) }
        errors << "#{path}: кейс без требования" if refs.empty?
        (refs - rs.map(&:id)).each { |id| errors << "#{path}: требование #{id} не найдено в узле" }
        next if c["status"] == "obsolete" || rs.empty?

        exp_prio = rs.map { |r| band(r.risk) }.max_by { |b| PRIO_ORDER[b] }
        errors << "#{path}: priority #{c['priority']}, по риску требований #{exp_prio}" if c["priority"] != exp_prio
        exp_oracle = rs.min_by { |r| ORACLE_RANK[r.oracle].to_i }.oracle
        errors << "#{path}: oracle #{c['oracle']}, по требованиям #{exp_oracle} (слабейший)" if c["oracle"] != exp_oracle
        if c["suite"] == "smoke"
          errors << "#{path}: Smoke только позитивный" unless c["polarity"] == "positive"
          errors << "#{path}: Smoke только при требовании с Влиянием 3" unless rs.map(&:i).include?(3)
        end
        c["automation"].each do |a|
          errors << "#{path}: automation.status «#{a['status']}»" unless AUTO_STATUSES.include?(a["status"])
          errors << "#{path}: файл автотеста не найден: #{a['path']}" unless a["path"] && File.file?(a["path"])
          if a["status"] == "verified" && a["example"].to_s.empty? && a["ref"].to_s.empty?
            errors << "#{path}: verified без example или ref (какой пример прочитан?)"
          end
        end
        warnings << "#{path}: автотест уже закрепляет поведение с открытым вопросом (оракул open)" if c["oracle"] == "open" && verified?(c)
        if verified?(c) && c["automation"].any? { |a| a["status"] == "partial" }
          warnings << "#{path}: verified и partial в одном кейсе: убедись, что verified-пример проверяет весь исход"
        end
      end
    end
  end
  repo.module_names.each do |mod|
    e2e_smoke = repo.leaves_of(mod).flat_map(&:live_cases).count { |c| c["suite"] == "smoke" && c["layer"] == "E2E" }
    minutes = e2e_smoke * E2E_SECONDS / 60.0
    warnings << "#{mod}: E2E-часть Smoke ≈ #{minutes.round(1)} мин, бюджет #{SMOKE_BUDGET_MIN} мин (smoke.budget_minutes)" if minutes > SMOKE_BUDGET_MIN
  end
  ids.each { |id, paths| errors << "#{id}: повторяется в #{paths.join(', ')}" if paths.size > 1 }
  derived_files(repo).each do |file, content|
    errors << "#{file}: устарел, запусти `tc.rb build`" unless File.exist?(file) && File.read(file) == content
  end
  [errors, warnings]
end

# ------------------------------------------------------------------ risk

def risk!(repo, mod, since)
  leaves = repo.leaves_of(mod)
  counts = leaves.to_h do |lf|
    paths = lf.paths.flat_map { |p| Dir.glob(p) }
    n = paths.empty? ? 0 : IO.popen(["git", "log", "--since=#{since}", "--format=%h", "-i", "-E", "--grep=#{FIX_RE}", "--", *paths], err: File::NULL, &:read).split("\n").uniq.size
    [lf, n]
  end
  # Терцили по различным ненулевым значениям: при малых числах исправлений обычные терцили схлопываются из-за повторов.
  distinct = counts.values.select(&:positive?).uniq.sort
  level = ->(n) { n.zero? ? 1 : 1 + (distinct.index(n) * 3 / distinct.size) }
  puts "Исправлений с #{since}; различные ненулевые значения #{distinct.inspect} делятся на терцили 1/2/3; ноль → 1"
  counts.each do |lf, n|
    lv = level.(n)
    puts format("%-60s %3d → В=%d", repo.rel(lf.dir), n, lv)
    path = File.join(lf.dir, "_requirements.md")
    lines = File.readlines(path, chomp: true)
    lf.reqs.each do |r|
      cells = lines[r.line].split("|", -1)
      cells[5] = " #{lv} "
      cells[7] = " #{lv * r.i} "
      lines[r.line] = cells.join("|")
      r.l = lv
      r.risk = lv * r.i
    end
    File.write(path, "#{lines.join("\n")}\n")
    lf.cases.each do |c|
      rs = Array(c["requirements"]).filter_map { |id| lf.req(id) }
      next if rs.empty?

      prio = rs.map { |r| band(r.risk) }.max_by { |b| PRIO_ORDER[b] }
      text = File.read(c["_path"])
      File.write(c["_path"], text.sub(/^priority: .*$/, "priority: #{prio}"))
    end
  end
end

cmd, *rest = ARGV.reject { |a| a.start_with?("--config=") }
positional = rest.reject { |a| a.start_with?("--") }
root = positional.first && Dir.exist?(positional.first) ? positional.shift : setting("test_cases", "root", default: nil)
abort "usage: tc.rb build|check|risk [root] [module ...] [--since=YYYY-MM-DD] [--config=PATH]\nroot не указан и нет test_cases.root в #{CONFIG_PATH}" unless %w[build check risk].include?(cmd) && root && Dir.exist?(root)
since = rest.find { |a| a.start_with?("--since=") }&.split("=", 2)&.last || (Date.today << RISK_MONTHS).iso8601
mods = positional
repo = Repo.new(root, mods)
case cmd
when "build"
  derived_files(repo).each { |file, content| File.write(file, content) }
  puts "built: #{repo.module_names.reject { |m| repo.leaves_of(m).any?(&:legacy) }.join(', ')}"
when "check"
  errors, warnings = check(repo)
  warnings.sort_by { |w| w.include?("после сверки") ? 0 : 1 }.first(15).each { |w| puts "warn: #{w}" }
  puts "warnings: #{warnings.size}" unless warnings.empty?
  errors.first(80).each { |e| puts "error: #{e}" }
  puts errors.empty? ? "ok: #{repo.module_names.join(', ')}" : "errors: #{errors.size}"
  exit(errors.empty? ? 0 : 1)
when "risk"
  abort "risk: укажи один модуль" unless mods.size == 1
  risk!(repo, mods.first, since)
end
