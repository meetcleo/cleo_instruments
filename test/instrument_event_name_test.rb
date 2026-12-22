# typed: false
# frozen_string_literal: true

require 'test_helper'
require 'cleo_instruments/instrument_event_name'

module CleoInstruments
  class InstrumentEventNameTest < Minitest::Test
    test 'converts class name to dot notation and removes instrument suffix' do
      class_name = 'CleoInstruments::RenderInstrument'
      expected_event_name = 'render.cleo_instruments'

      event_name = InstrumentEventName.new(class_name)

      assert_equal expected_event_name, event_name.to_s
    end

    test 'handles non-namespaced class name with instrument suffix' do
      class_name = 'RenderInstrument'
      expected_event_name = 'render'

      event_name = InstrumentEventName.new(class_name)

      assert_equal expected_event_name, event_name.to_s
    end

    test 'handles multi-level namespaced class name with instrument suffix' do
      class_name = 'CleoInstruments::Views::RenderInstrument'
      expected_event_name = 'render.views.cleo_instruments'

      event_name = InstrumentEventName.new(class_name)

      assert_equal expected_event_name, event_name.to_s
    end
  end
end
