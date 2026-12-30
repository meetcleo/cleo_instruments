# frozen_string_literal: true

module CleoInstruments
  module Services
    # Times each event's duration along with some meaningful labels.
    class DefaultTimingService
      include TimingService
      include SafelistedPayloads

      def time(event:)
        CleoInstruments.metric_reporter.measure(event.name, event.duration,
                                                **safe_payload(event:))
      end
    end
  end
end
