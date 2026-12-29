# frozen_string_literal: true

module CleoInstruments
  # EventHandler manages events within CleoInstruments, ensuring each event
  # is registered and instrumented appropriately.
  class EventHandler
    require_relative 'instrument_class_resolver'
    require 'forwardable'

    extend Forwardable

    # Provides a reader for the instrument class resolver instance
    # @return [InstrumentClassResolver]
    attr_reader :instrument_class_resolver

    # Initializes the EventHandler with an optional instrument class resolver.
    # If none is provided, a new InstrumentClassResolver instance is created.
    #
    # @param instrument_class_resolver [InstrumentClassResolver] the resolver used to find instrument classes for events.
    def initialize(instrument_class_resolver = InstrumentClassResolver.new)
      @instrument_class_resolver = instrument_class_resolver
    end

    # Handles an event by registering its instrument and forwarding the event
    # to the subscriber framework for instrumentation. It checks if the event
    # is already registered, and if not, it registers the instrument class
    # found by the resolver.
    #
    # @param event_name [String] the name of the event to handle
    # @param extra [Hash] additional data to pass with the event
    # @yield an optional block to be executed in the context of the event
    def handle(event_name, **extra, &)
      unless subscriber_registry.registered?(event_name)
        register_instrument_for_event_name!(event_name)
      end
      subscriber_framework.instrument(event_name, **extra, &)
    end

    private

    # Delegates the logger method to the CleoInstruments module.
    def_delegator :CleoInstruments, :logger

    # Delegates the subscriber framework accessor to the CleoInstruments module.
    def_delegator :CleoInstruments, :subscriber_framework

    # Delegates the subscriber registry accessor to the CleoInstruments module.
    def_delegator :CleoInstruments, :subscriber_registry

    # Registers the instrument class for a given event name if not already
    # registered.
    #
    # @param event_name [String] the name of the event for which to register an instrument
    def register_instrument_for_event_name!(event_name)
      instrument_class = instrument_class_resolver.find_class(event_name)
      if instrument_class.nil?
        logger.debug do
          "Unknown instrument for event #{event_name}. Event will be ignored"
        end
        return
      end
      subscriber_registry.register_subscriber(event_name, instrument_class)
    end
  end
end
