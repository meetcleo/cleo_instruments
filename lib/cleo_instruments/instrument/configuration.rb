# frozen_string_literal: true

module CleoInstruments
  class Instrument
    # Configuration data for an Instrument
    # Since we can configure the instrument at the class level, but consume the instrument
    # as an instance, extracting the configuration helps to reduce duplication when
    # referring to the same properties at different levels of abstraction.
    class Configuration
      require_relative '../services'

      attr_writer :count_events,
                  :gauge_events,
                  :handle_exceptions,
                  :log_events,
                  :time_events,
                  :counting_service,
                  :exception_handling_service,
                  :gauging_service,
                  :logging_service,
                  :timing_service

      def initialize
        @count_events = false
        @gauge_events = false
        @handle_exceptions = false
        @log_events = false
        @time_events = false

        @counting_service = Services::DefaultCountingService.new
        @exception_handling_service = Services::DefaultExceptionHandlingService.new
        # No default: a gauge has to be told which payload keys are its readings.
        @gauging_service = nil
        @logging_service = Services::DefaultLoggingService.new
        @timing_service = Services::DefaultTimingService.new
      end

      # Should this Instrument count events?
      # @return [Boolean]
      def count_events?
        @count_events
      end

      # Should this Instrument report payload measurements as gauges?
      # @return [Boolean]
      def gauge_events?
        @gauge_events
      end

      def handle_exceptions?
        @handle_exceptions
      end

      # Should this Instrument log events?
      # @return [Boolean]
      def log_events?
        @log_events
      end

      # Should this Instrument time events?
      # @return [Boolean]
      def time_events?
        @time_events
      end

      def counting_service
        return Services::NullCountingService.new unless count_events?

        @counting_service || raise(Services::MissingServiceError)
      end

      def gauging_service
        return Services::NullGaugingService.new unless gauge_events?

        @gauging_service || raise(Services::MissingServiceError)
      end

      def exception_handling_service
        unless handle_exceptions?
          return Services::NullExceptionHandlingService.new
        end

        @exception_handling_service || raise(Services::MissingServiceError)
      end

      def logging_service
        return Services::NullLoggingService.new unless log_events?

        @logging_service || raise(Services::MissingServiceError)
      end

      def timing_service
        return Services::NullTimingService.new unless time_events?

        @timing_service || raise(Services::MissingServiceError)
      end
    end
  end
end
