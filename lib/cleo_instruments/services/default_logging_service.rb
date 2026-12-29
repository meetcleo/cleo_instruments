# frozen_string_literal: true

module CleoInstruments
  module Services
    # Logs each event's name and allowed payload keys on CleoInstruments.logger.
    class DefaultLoggingService
      include Services::LoggingService
      include SafelistedPayloads

      # Log every event unless a lower rate is given.
      DEFAULT_SAMPLE_RATE = 1.0

      def initialize(sample_rate: DEFAULT_SAMPLE_RATE, **)
        @sample_rate = sample_rate
        super(**)
      end

      def log(event:)
        return unless rand < @sample_rate

        CleoInstruments.logger.info(message: event.name,
                                    payload: safe_payload(event:))
      end
    end
  end
end
