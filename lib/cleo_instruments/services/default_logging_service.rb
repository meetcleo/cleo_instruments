# typed: false
# frozen_string_literal: true

module CleoInstruments
  module Services
    class DefaultLoggingService
      include Services::LoggingService
      include SafelistedPayloads

      def initialize(sample_rate: 1.0, **)
        @sample_rate = sample_rate
        super(**)
      end

      def log(event:)
        return unless rand < @sample_rate

        CleoInstruments.logger.info(message: event.name, payload: safe_payload(event:))
      end
    end
  end
end
