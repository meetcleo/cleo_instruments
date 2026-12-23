# typed: false

# frozen_string_literal: true

module CleoInstruments
  module Services
    # The default LoggingService when an Instrument's `#log_events?` is false.
    # Does no work. This class exists for API consistency.
    class NullLoggingService
      include LoggingService
    end
  end
end
