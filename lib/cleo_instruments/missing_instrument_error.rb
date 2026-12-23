# typed: false
# frozen_string_literal: true

module CleoInstruments
  # Exception called when an Instrument's class can't be found via its event name
  class MissingInstrumentError < StandardError
  end
end
