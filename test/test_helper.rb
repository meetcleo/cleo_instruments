# typed: false
# frozen_string_literal: true

require 'bundler/setup'
require 'minitest/autorun'
require 'minitest/hooks/test'
require 'mocha/minitest'
require 'climate_control'
require 'active_support/core_ext/string/inflections'

require 'cleo_instruments'

module CleoInstrumentsTestExtensions
  def self.included(base)
    base.extend(ClassMethods)
  end

  module ClassMethods
    def test(name, &)
      define_method("test_#{name.gsub(/\s+/, '_')}", &)
    end
  end

  def described_class
    parts = self.class.name.split('::')
    class_name = parts.last.sub(/Test$/, '')
    parent_module = parts[0..-2].inject(Object) { |mod, name| mod.const_get(name) }
    parent_module.const_get(class_name)
  end
end

Minitest::Test.include(CleoInstrumentsTestExtensions)

# TODO: Migrate tests to Minitest::Test and remove this shim
module ActiveSupport
  class TestCase < Minitest::Test
    include Minitest::Hooks
  end
end
