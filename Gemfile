# frozen_string_literal: true

source 'https://rubygems.org'

gem 'ci-queue', github: 'dblock/ci-queue', branch: 'dblock/actions-queue', glob: 'ruby/*.gemspec'
gem 'minitest'
gem 'rake'
gem 'specbandit'

# specbandit requires this at load time without declaring it.
gem 'rspec-core'

# ci-queue requires these at run time without declaring them.
gem 'base64'
gem 'cgi'
gem 'concurrent-ruby'
gem 'minitest-reporters'
gem 'redis', '~> 5.0'
gem 'rexml'
