# typed: false
# frozen_string_literal: true

require 'test_helper'
require 'cleo_instruments/instrument'

module CleoInstruments
  class InstrumentTest < Minitest::Test
    StubEvent = Struct.new(:name, :start, :ending, :transaction_id, :payload)

    test '.count_events? defaults to false' do
      instrument = Class.new(Instrument)
      refute_predicate instrument, :count_events?
    end

    test '.log_events? defaults to false' do
      instrument = Class.new(Instrument)
      refute_predicate instrument, :log_events?
    end

    test '.time_events? defaults to false' do
      instrument = Class.new(Instrument)
      refute_predicate instrument, :time_events?
    end

    test '.handle_exceptions? defaults to false' do
      instrument = Class.new(Instrument)
      refute_predicate instrument, :handle_exceptions?
    end

    test '.count_events? is set via .count_events=' do
      instrument_class = Class.new(Instrument)
      refute_predicate instrument_class, :count_events?
      instrument_class.count_events = true
      assert_predicate instrument_class, :count_events?
    end

    test '.log_events? is set via .log_events=' do
      instrument_class = Class.new(Instrument)
      refute_predicate instrument_class, :log_events?
      instrument_class.log_events = true
      assert_predicate instrument_class, :log_events?
    end

    test '.handle_exceptions? is set via .handle_exceptions=' do
      instrument_class = Class.new(Instrument)
      refute_predicate instrument_class, :handle_exceptions?
      instrument_class.handle_exceptions = true
      assert_predicate instrument_class, :handle_exceptions?
    end

    test '.time_events? is set via .time_events=' do
      instrument_class = Class.new(Instrument)
      refute_predicate instrument_class, :time_events?
      instrument_class.time_events = true
      assert_predicate instrument_class, :time_events?
    end

    test '.gauge_events? defaults to false' do
      instrument = Class.new(Instrument)
      refute_predicate instrument, :gauge_events?
    end

    test '.gauge_events? is set via .gauge_events=' do
      instrument_class = Class.new(Instrument)
      refute_predicate instrument_class, :gauge_events?
      instrument_class.gauge_events = true
      assert_predicate instrument_class, :gauge_events?
    end

    test '.gauging_service has no default, so gauging without one is an error' do
      instrument_class = Class.new(Instrument)
      instrument_class.gauge_events = true

      assert_raises(Services::MissingServiceError) { instrument_class.gauging_service }
    end

    test '#call calls services on event handling' do
      counting_service = mock('CountingService')
      counting_service.expects(:count)
      gauging_service = mock('GaugingService')
      gauging_service.expects(:gauge)
      logging_service = mock('LoggingService')
      logging_service.expects(:log)
      timing_service = mock('TimingService')
      timing_service.expects(:time)
      handling_service = mock('ExceptionHandlingService')
      handling_service.expects(:handle)

      instrument_class = Class.new(Instrument)
      instrument_class.configuration.then do |config|
        config.count_events = true
        config.counting_service = counting_service
        config.gauge_events = true
        config.gauging_service = gauging_service
        config.log_events = true
        config.logging_service = logging_service
        config.timing_service = timing_service
        config.time_events = true
        config.exception_handling_service = handling_service
        config.handle_exceptions = true
      end

      instrument = instrument_class.new(StubEvent)

      instrument.call(*build_event_params)
    end

    test '.event_name is the event_pattern as a String' do
      instrument_class = Class.new(Instrument)
      instrument_class.event_pattern = InstrumentEventName.new('Payments::ThingHappenedInstrument')

      assert_instance_of String, instrument_class.event_name
      assert_equal 'thing_happened.payments', instrument_class.event_name
    end

    test '.event_name is nil when the event_pattern is a Regexp' do
      instrument_class = Class.new(Instrument)
      instrument_class.event_pattern = /thing_.*\.payments/

      assert_nil instrument_class.event_name
    end

    private

    def build_event_params
      start = Time.now.to_f
      ending = Time.now.to_f + 0.5
      transaction_id = Random.uuid
      payload = { key: 'value' }

      ['event.name', start, ending, transaction_id, payload]
    end
  end
end
