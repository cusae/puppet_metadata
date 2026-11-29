# frozen_string_literal: true

source 'https://rubygems.org'

gemspec

# Temporary until beaker-hostgenerator 3.8.2 is released. The released 3.8.1
# gem does not support the FreeBSD 14 and 15 tokens.
gem 'beaker-hostgenerator', git: 'https://github.com/voxpupuli/beaker-hostgenerator.git', ref: 'ede6dfe97ea6f371e782463f7869f365cf907457', require: false

group :release, optional: true do
  gem 'faraday-retry', '~> 2.1', require: false
  gem 'github_changelog_generator', '~> 1.18.0', require: false
end
