# frozen_string_literal: true

# `rake release` only creates and pushes the tag.
# The gem itself is published by .github/workflows/release.yml.
ENV['gem_push'] = 'no'

require 'bundler/gem_tasks'
require 'rspec/core/rake_task'

RSpec::Core::RakeTask.new(:spec)

require 'rubocop/rake_task'

RuboCop::RakeTask.new

task default: %i[spec rubocop]
