# frozen_string_literal: true

module CleoInstruments
  module Services
    # Counts each event by incrementing a metric named after the event on
    # CleoInstruments.metric_reporter, tagged with the allowed payload keys.
    class DefaultCountingService
      include CountingService
      include SafelistedPayloads

      def count(event:)
        CleoInstruments.metric_reporter.increment(event.name,
                                                  **safe_payload(event:))
      end
    end
  end
end
