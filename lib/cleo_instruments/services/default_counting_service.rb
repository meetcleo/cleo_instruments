# typed: false
# frozen_string_literal: true

module CleoInstruments
  module Services
    class DefaultCountingService
      include CountingService
      include SafelistedPayloads

      def count(event:)
        CleoInstruments.metric_reporter.increment(event.name, **safe_payload(event:))
      end
    end
  end
end
