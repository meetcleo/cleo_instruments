# frozen_string_literal: true

require 'test_helper'
require 'cleo_instruments/instrument_class_resolver'
module CleoInstruments
  class InstrumentClassResolverTest < Minitest::Test
    test '#find_class successfully resolves an existing instrument class' do
      Object.const_set(:TestInstrument, Class.new)

      resolver = InstrumentClassResolver.new
      assert_equal TestInstrument, resolver.find_class('test')

      # Clean up the dynamically defined class.
      Object.send(:remove_const, 'TestInstrument')
    end

    test '#find_class successfully resolves a namespaced instrument class' do
      tset_namespace = Object.const_set(:TestNamespace, Module.new)
      tset_namespace.const_set(:TestInstrument, Class.new)

      resolver = InstrumentClassResolver.new
      assert_equal TestNamespace::TestInstrument,
                   resolver.find_class('test.test_namespace')

      # Clean up the dynamically defined class.
      Object.send(:remove_const, 'TestNamespace')
    end

    test '#find_class raises error when instrument class is missing' do
      resolver = InstrumentClassResolver.new

      assert_raises(MissingInstrumentError) do
        resolver.find_class('non_existent')
      end
    end
  end
end
