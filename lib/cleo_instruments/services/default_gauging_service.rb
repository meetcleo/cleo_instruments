# frozen_string_literal: true

module CleoInstruments
  module Services
    # Reports each configured measurement in the event payload as a gauge named
    # `<event name>.<measurement>`, tagged with the safe-listed payload keys. A measurement
    # missing from the payload is skipped rather than reported as zero, so an emitter can leave
    # one out without writing a misleading sample.
    #
    # @example
    #   self.gauge_events = true
    #   self.gauging_service = CleoInstruments::Services::DefaultGaugingService.new(
    #     measurements: %i[candidates oldest_age_days],
    #     allow_payload_keys: %i[queue],
    #   )
    #   # an event 'scan.backlog' with payload { candidates: 12, oldest_age_days: 3, queue: 'low' }
    #   # reports scan.backlog.candidates=12 and scan.backlog.oldest_age_days=3, both tagged queue=low
    class DefaultGaugingService
      include GaugingService
      include SafelistedPayloads

      # @param measurements [Array<Symbol>] payload keys whose values are the gauge readings
      def initialize(measurements:)
        @measurements = Array(measurements).map(&:to_sym)
      end

      def gauge(event:)
        # A reading has no exception to report; the default exception_class tag is for counters.
        tags = safe_payload(event:).except(:exception_class)
        measurements.each do |measurement|
          value = event.payload[measurement]
          next if value.nil?

          CleoInstruments.metric_reporter.gauge("#{event.name}.#{measurement}",
                                                value, **tags)
        end
      end

      private

      attr_reader :measurements
    end
  end
end
