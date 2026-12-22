# typed: false

# frozen_string_literal: true

module CleoInstruments
  module Services
    # The default CountingService when an Instrument's `#count_events?` is false.
    # Does no work. This class exists for API consistency.
    class NullCountingService
      include CountingService
    end
  end
end
