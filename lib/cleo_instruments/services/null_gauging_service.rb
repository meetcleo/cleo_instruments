# typed: false
# frozen_string_literal: true

module CleoInstruments
  module Services
    # The default GaugingService when an Instrument's `#gauge_events?` is false.
    # Does no work. This class exists for API consistency.
    class NullGaugingService
      include GaugingService
    end
  end
end
