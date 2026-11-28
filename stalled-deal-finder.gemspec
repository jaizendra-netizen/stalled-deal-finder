# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name = 'stalled-deal-finder'
  s.version = '1.0.0'
  s.summary = 'List open deals that sat in a pipeline stage longer than that stage allows'
  s.description = 'Ruby CLI and library: from a deals CSV with the date each deal entered its stage, list the deals older than your per-stage day limits, biggest first, with the amount sitting in stalled deals. Offline.'
  s.authors = ['OneGTMLab']
  s.email = ['account@onegtmlab.dev']
  s.homepage = 'https://www.onegtmlab.dev/glossary/sales-pipeline'
  s.license = 'MIT'
  s.required_ruby_version = '>= 2.7'
  s.files = Dir['lib/**/*.rb', 'bin/*', 'README.md', 'LICENSE']
  s.bindir = 'bin'
  s.executables = ['stalled-deal-finder']
  s.add_dependency 'csv'
  s.metadata = {
    'homepage_uri' => 'https://www.onegtmlab.dev/glossary/sales-pipeline',
    'source_code_uri' => 'https://github.com/jaizendra-netizen/stalled-deal-finder',
    'documentation_uri' => 'https://www.onegtmlab.dev/glossary/sales-pipeline'
  }
end
