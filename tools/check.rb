#!/usr/bin/env ruby
# frozen_string_literal: true

# Проверка пакета flagridge-qa перед коммитом и в CI:
#   ruby tools/check.rb
# 1. Правила и прецеденты: фронтматтер Flagridge, уникальные id, ссылки flagridge.qa.* ведут на существующие id.
# 2. Скиллы: SKILL.md с name и description, name совпадает с каталогом.
# 3. Независимость: ни одного слова из tools/banned-words.txt (имена проектов, их стенды, номера задач).
# 4. Вес правил, которые Flagridge грузит в каждую сессию: предупреждение сверх бюджета.
# 5. Ruby-скрипты синтаксически корректны, шаблон конфига — валидный YAML.

require "yaml"

Encoding.default_external = Encoding::UTF_8
ROOT = File.expand_path("..", __dir__)
RULES_BUDGET_BYTES = 60_000
errors = []
warnings = []

def front_matter(path)
  text = File.read(path)
  yaml = text[/\A---\n(.*?)\n---\n/m, 1]
  yaml ? YAML.safe_load(yaml) : nil
end

rule_files = Dir[File.join(ROOT, "company", "rules", "*.md")]
precedent_files = Dir[File.join(ROOT, "company", "precedents", "*.md")]
ids = {}

(rule_files + precedent_files).each do |path|
  rel = path.sub("#{ROOT}/", "")
  meta = front_matter(path)
  next errors << "#{rel}: нет фронтматтера" unless meta

  required = %w[id title roles stages]
  required += %w[severity overridable] if rule_files.include?(path)
  (required - meta.keys).each { |key| errors << "#{rel}: нет поля #{key}" }
  errors << "#{rel}: severity «#{meta['severity']}»" if meta["severity"] && !%w[mandatory advisory].include?(meta["severity"])
  errors << "#{rel}: id не начинается с flagridge.qa." unless meta["id"].to_s.start_with?("flagridge.qa.")
  errors << "#{rel}: id #{meta['id']} уже в #{ids[meta['id']]}" if ids.key?(meta["id"])
  ids[meta["id"]] = rel
end

text_files = Dir[File.join(ROOT, "**", "*.{md,yml,json,rb}")].reject { |path| path.include?("/.git/") }
text_files.reject { |path| path == __FILE__ }.each do |path|
  rel = path.sub("#{ROOT}/", "")
  File.read(path).scan(/flagridge\.qa\.[a-z0-9.-]+[a-z0-9]/).uniq.each do |ref|
    errors << "#{rel}: ссылка на несуществующее правило #{ref}" unless ids.key?(ref)
  end
end

Dir[File.join(ROOT, "plugin", "skills", "*")].each do |dir|
  skill = File.join(dir, "SKILL.md")
  rel = skill.sub("#{ROOT}/", "")
  next errors << "#{rel}: нет файла" unless File.file?(skill)

  meta = front_matter(skill) || {}
  %w[name description].each { |key| errors << "#{rel}: нет поля #{key}" if meta[key].to_s.empty? }
  errors << "#{rel}: name «#{meta['name']}» не совпадает с каталогом" if meta["name"] && meta["name"] != File.basename(dir)
end

banned_file = File.join(ROOT, "tools", "banned-words.txt")
banned = File.readlines(banned_file, chomp: true).map(&:strip).reject { |line| line.empty? || line.start_with?("#") }
pattern = Regexp.union(banned.map { |word| Regexp.new(Regexp.escape(word), Regexp::IGNORECASE) })
text_files.reject { |path| path == banned_file || path == __FILE__ }.each do |path|
  rel = path.sub("#{ROOT}/", "")
  File.readlines(path).each_with_index do |line, index|
    found = line[pattern]
    errors << "#{rel}:#{index + 1}: проектное слово «#{found}»" if found
  end
end

rules_bytes = rule_files.sum { |path| File.size(path) }
if rules_bytes > RULES_BUDGET_BYTES
  warnings << "правила весят #{rules_bytes} байт, бюджет #{RULES_BUDGET_BYTES}: Flagridge грузит их в каждую сессию, подробности — в справку скиллов"
end

Dir[File.join(ROOT, "**", "*.rb")].each do |path|
  ok = system("ruby", "-c", path, out: File::NULL, err: File::NULL)
  errors << "#{path.sub("#{ROOT}/", '')}: синтаксическая ошибка Ruby" unless ok
end
Dir[File.join(ROOT, "plugin", "templates", "*.yml"), File.join(ROOT, "examples", "**", "*.yml")].each do |path|
  YAML.safe_load(File.read(path))
rescue Psych::Exception => error
  errors << "#{path.sub("#{ROOT}/", '')}: YAML: #{error.message}"
end

warnings.each { |warning| puts "warn: #{warning}" }
errors.each { |error| puts "error: #{error}" }
puts errors.empty? ? "ok: правил #{rule_files.size} (#{rules_bytes} байт), прецедентов #{precedent_files.size}, скиллов #{Dir[File.join(ROOT, 'plugin', 'skills', '*')].size}" : "errors: #{errors.size}"
exit(errors.empty? ? 0 : 1)
