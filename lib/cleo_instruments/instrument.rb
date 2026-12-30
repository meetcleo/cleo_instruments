# frozen_string_literal: true

module CleoInstruments
  # Base class for defining a new instrument within the application.
  # This class provides a structured way to create custom instrumentations
  # that can handle various aspects like event counting, exception handling,
  # event logging, and timing events. It allows the configuration of different
  # services to handle these aspects.
  #
  # @example Count render events, using the default CountingService
  #   module ActionView
  #     class RenderInstrument < CleoInstruments::Instrument
  #       self.count_events = true
  #     end
  #   end
  #
  # @example Count, gauge, time and log render events, and handle exceptions
  #   # The handle method performs additional custom work...
  #   module ActionView
  #     class RenderInstrument < CleoInstruments::Instrument
  #       self.count_events = true
  #       self.handle_exceptions = true
  #       self.log_events = true
  #       self.time_events = true
  #       self.gauge_events = true
  #
  #       self.counting_service = CleoInstruments::Services::MyCountingService.new
  #       self.gauging_service = CleoInstruments::Services::DefaultGaugingService.new(measurements: %i[depth])
  #       self.exception_handling_service = CleoInstruments::Services::MyErrorService.new
  #       self.logging_service = CleoInstruments::Services::MyLoggingService.new
  #       self.timing_service = CleoInstruments::Services::MyTimingService.new
  #
  #       def handle(event:)
  #         EventStore.record(event)
  #       end
  #     end
  #   end
  class Instrument
    extend Forwardable

    require 'active_support/notifications'
    require_relative 'instrument/configuration'

    # Raised when the framework cannot map an instrument to an event name or
    # pattern.
    class UnnamedInstrumentError < StandardError
      def message
        'Cannot infer the event_pattern for an anonymous Instrument class'
      end
    end
    class << self
      extend Forwardable

      # We automatically create a Configuration object for each Instrument
      # @return [Configuration]
      attr_writer :configuration
      # Allows us to specify a pattern for event names to listen for
      # @return [String, Regexp]
      attr_writer :event_pattern

      def_delegator :configuration, :count_events?
      def_delegator :configuration, :count_events=
      def_delegator :configuration, :handle_exceptions?
      def_delegator :configuration, :handle_exceptions=
      def_delegator :configuration, :log_events?
      def_delegator :configuration, :log_events=
      def_delegator :configuration, :time_events?
      def_delegator :configuration, :time_events=

      # Should this Instrument report payload measurements as gauges?
      def_delegator :configuration, :gauge_events?
      def_delegator :configuration, :gauge_events=

      # Delegates service accessors individually
      def_delegator :configuration, :counting_service
      def_delegator :configuration, :counting_service=
      def_delegator :configuration, :exception_handling_service
      def_delegator :configuration, :exception_handling_service=
      def_delegator :configuration, :logging_service
      def_delegator :configuration, :logging_service=
      def_delegator :configuration, :timing_service
      def_delegator :configuration, :timing_service=
      def_delegator :configuration, :gauging_service
      def_delegator :configuration, :gauging_service=

      def_delegator :name, :nil?, :anonymous?
      def_delegator :CleoInstruments, :subscriber_registry
      private :subscriber_registry

      def inherited(klass)
        klass.configuration = Configuration.new
        # Don't subscribe if the Instrument class is anonymous. Anonymous Instruments
        # should be manually subscribed because their event_pattern won't be defined yet
        return if klass.anonymous?

        klass.register_instrument_in_subscriber_registry!
      end

      def register_instrument_in_subscriber_registry!
        subscriber_registry.register_subscriber(event_pattern, self)
      end

      # Stores the configuration for the given class. These attributes
      # are also accessed at the instance level, and so extracting the
      # configuration makes it easier to share across two layers of abstraction.
      #
      # @return [Configuration]
      def configuration
        @configuration ||= Configuration.new
      end

      def event_pattern
        return @event_pattern if defined?(@event_pattern)

        raise UnnamedInstrumentError if name.blank?

        InstrumentEventName.new(name)
      end

      def event_name
        event_pattern.to_s unless event_pattern.is_a?(Regexp)
      end
    end

    # Instance-level delegation to class configuration.
    def_delegator 'self.class', :configuration
    private :configuration

    def_delegator :configuration, :time_events?
    def_delegator :configuration, :counting_service
    def_delegator :configuration, :exception_handling_service
    def_delegator :configuration, :logging_service
    def_delegator :configuration, :timing_service
    def_delegator :configuration, :gauging_service

    attr_reader :event_class
    private :event_class

    def initialize(event_class = ActiveSupport::Notifications::Event)
      @event_class = event_class
    end

    # Main method to handle the instrumented event. Calls various services
    # to handle counting, gauging, logging, timing, and exception handling for
    # the event. Takes the arguments that ActiveSupport::Notifications passes to
    # a subscriber, and builds the event from them.
    #
    # @example
    #   instrument = CleoInstruments::Instrument.new
    #   # (You shouldn't have to call this yourself)
    #   ActiveSupport::Notifications.subscribe('foo.bar', instrument)
    #
    # @see SubscriberRegistry#register_subscriber
    #
    # @return [void]
    def call(*)
      event = event_class.new(*)
      count_event(event)
      gauge_event(event)
      log_event(event)
      time_event(event)
      handle_exception(event)

      handle(event:)
    end

    private

    # Placeholder for handling the event, intended to be overridden in subclasses.
    #
    # @param event [ActiveSupport::Notifications::Event] The event to be handled
    # @return [void]
    #
    # @example
    #   def handle(event:)
    #     # Custom handling logic here
    #   end
    def handle(event:)
      # :noop:
    end

    # Calls the counting service to count the event.
    #
    # @param event [ActiveSupport::Notifications::Event] The event to count
    # @return [void]
    def count_event(event)
      counting_service.count(event:)
    end

    # Calls the gauging service to report the event's measurements.
    #
    # @param event [ActiveSupport::Notifications::Event] The event carrying the measurements
    # @return [void]
    def gauge_event(event)
      gauging_service.gauge(event:)
    end

    # Calls the exception handling service to handle any exceptions in the event.
    #
    # @param event [ActiveSupport::Notifications::Event] The event which may contain exceptions
    # @return [void]
    def handle_exception(event)
      exception_handling_service.handle(event:)
    end

    # Calls the logging service to log the event.
    #
    # @param event [ActiveSupport::Notifications::Event] The event to log
    # @return [void]
    def log_event(event)
      logging_service.log(event:)
    end

    # Calls the timing service to time the event.
    #
    # @param event [ActiveSupport::Notifications::Event] The event to time
    # @return [void]
    def time_event(event)
      timing_service.time(event:)
    end
  end
end
