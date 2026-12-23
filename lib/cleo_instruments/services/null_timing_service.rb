# typed: false

# frozen_string_literal: true

module CleoInstruments
  module Services
    # The default TimingService when an Instrument's `#time_events?` is false.
    # Does no work. This class exists for API consistency.
    class NullTimingService
      include TimingService
    end
  end
end
