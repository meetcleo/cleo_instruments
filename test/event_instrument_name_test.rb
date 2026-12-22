# typed: false
# frozen_string_literal: true

require 'test_helper'
require 'cleo_instruments/event_instrument_name'

module CleoInstruments
  class EventInstrumentNameTest < Minitest::Test
    test 'converts dot notation to class name' do
      event_name = 'render.action_view'
      expected_class_name = 'ActionView::RenderInstrument'

      instrument_name = EventInstrumentName.new(event_name)

      assert_equal expected_class_name, instrument_name.to_s
    end

    test 'handles single segment names' do
      event_name = 'render'
      expected_class_name = 'RenderInstrument'

      instrument_name = EventInstrumentName.new(event_name)

      assert_equal expected_class_name, instrument_name.to_s
    end

    test 'handles multi segment names' do
      event_name = 'bar.baz.foo'
      expected_class_name = 'Foo::Baz::BarInstrument'

      instrument_name = EventInstrumentName.new(event_name)

      assert_equal expected_class_name, instrument_name.to_s
    end

    test 'preserves pluralisation' do
      event_name = 'bars.baz.foos'
      expected_class_name = 'Foos::Baz::BarsInstrument'

      instrument_name = EventInstrumentName.new(event_name)

      assert_equal expected_class_name, instrument_name.to_s
    end
  end
end
