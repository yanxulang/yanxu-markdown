# frozen_string_literal: true

require "json"
require "pathname"

api_path = Pathname(ARGV.fetch(0)).expand_path
root = Pathname(ARGV.fetch(1, ".")).expand_path

required_files = %w[
  README.md
  LICENSE
  CHANGELOG.md
  COMPATIBILITY.md
  SECURITY.md
  CONTRIBUTING.md
  docs/API.md
  docs/GUIDE.md
  docs/语法.md
  docs/ARCHITECTURE.md
  docs/MIGRATION.md
  docs/PERFORMANCE.md
  docs/SECURITY_MODEL.md
  docs/RELEASE_NOTES_1.0.0.md
  docs/RELEASE_NOTES_1.0.1.md
]

missing_files = required_files.reject do |path|
  file = root / path
  file.file? && !file.zero?
end
abort "缺少文档：#{missing_files.join('、')}" unless missing_files.empty?

api = JSON.parse(api_path.read)
abort "API 清单格式必须是 1" unless api.fetch("format_version") == 1
abort "API 清单语言必须是 yanxu" unless api.fetch("language") == "yanxu"
abort "API 清单模块必须是言章" unless api.fetch("module") == "言章"

declarations = api.fetch("declarations")
abort "顶层公开声明应为 28，实际为 #{declarations.length}" unless declarations.length == 28

invalid_names = declarations.reject do |declaration|
  declaration["name"].is_a?(String) && !declaration["name"].empty?
end
abort "API 清单含无效公开名称" unless invalid_names.empty?

names = declarations.map { |declaration| declaration.fetch("name") }
abort "API 清单含重复公开名称" unless names.uniq.length == names.length

api_document = (root / "docs/API.md").read
missing_names = names.reject { |name| api_document.include?("`#{name}`") }
abort "API 文档缺少：#{missing_names.join('、')}" unless missing_names.empty?

markdown_files = root.glob("**/*.md")
unbalanced_fences = markdown_files.reject do |file|
  file.read.lines.count { |line| line.start_with?("```") }.even?
end
unless unbalanced_fences.empty?
  paths = unbalanced_fences.map { |file| file.relative_path_from(root) }
  abort "代码围栏不成对：#{paths.join('、')}"
end

broken_links = []
markdown_files.each do |file|
  file.read.scan(/\[[^\]]+\]\(([^)]+)\)/).flatten.each do |link|
    next if link.match?(/\A(?:https?:|mailto:|#)/)

    relative = link.split("#", 2).first
    next if relative.empty?

    target = file.dirname / relative
    broken_links << "#{file.relative_path_from(root)}: #{link}" unless target.exist?
  end
end
abort "失效链接：\n#{broken_links.join("\n")}" unless broken_links.empty?

forbidden_placeholders = ["TODO", "FIXME", "计划完成", "理论支持", "预计成功"]
placeholder_hits = markdown_files.map do |file|
  content = file.read
  hit = forbidden_placeholders.find { |placeholder| content.include?(placeholder) }
  "#{file.relative_path_from(root)}: #{hit}" if hit
end.compact
abort "文档含占位陈述：\n#{placeholder_hits.join("\n")}" unless placeholder_hits.empty?

puts "文档通过：#{markdown_files.length} 个文件，#{declarations.length} 个公开声明"
