# frozen_string_literal: true

require 'test_helper'

module CleoInstruments
  class EventHandlerTest < Minitest::Test
    test '#handle registers and instruments an unregistered event' do
      CleoInstruments::InstrumentClassResolver.any_instance.stubs(:find_class).with('test.event')
        .returns(stub)
      event_name = 'test.event'
      mock_registry = mock
      mock_framework = mock
      CleoInstruments.stubs(:subscriber_registry).returns(mock_registry)
      CleoInstruments.stubs(:subscriber_framework).returns(mock_framework)

      mock_registry.stubs(:registered?).with(event_name).returns(false)
      mock_registry.expects(:register_subscriber).with(event_name,
                                                       anything).once
      mock_framework.expects(:instrument).with(event_name,
                                               data: 'extra_data').once

      described_class.new.handle(event_name, data: 'extra_data')
    end

    test '#handle instruments a registered event without registering' do
      event_name = 'registered_event'
      extra = { data: 'extra_data' }
      mock_registry = mock
      mock_framework = mock
      CleoInstruments.stubs(:subscriber_registry).returns(mock_registry)
      CleoInstruments.stubs(:subscriber_framework).returns(mock_framework)

      mock_registry.expects(:registered?).with(event_name).returns(true)
      mock_registry.expects(:register_subscriber).never
      mock_framework.expects(:instrument).with(event_name, **extra).once

      described_class.new.handle(event_name, **extra)
    end

    test '#handle logs debug message for event with unknown instrument' do
      event_name = 'unknown_event'
      logger_mock = mock
      CleoInstruments.stubs(:logger).returns(logger_mock)
      CleoInstruments::InstrumentClassResolver.any_instance.stubs(:find_class).returns(nil)
      registry = stub(registered?: false)
      CleoInstruments.stubs(:subscriber_registry).returns(registry)
      logger_mock.expects(:debug).once

      described_class.new.handle(event_name)
    end
  end
end
