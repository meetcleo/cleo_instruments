# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'minitest/test_task'

Minitest::TestTask.create do |t|
  t.test_globs = ['test/**/*_test.rb', 'test/test_cleo_instruments.rb']
end

require 'rubocop/rake_task'

RuboCop::RakeTask.new

task default: :test
