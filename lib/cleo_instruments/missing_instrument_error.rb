# frozen_string_literal: true

module CleoInstruments
  # Raised when an Instrument's class can't be found via its event name
  class MissingInstrumentError < StandardError
  end
end
