# typed: false
# frozen_string_literal: true

module CleoInstruments
  module Services
    # Raised when an Instrument is expected to have a service, but none is found
    class MissingServiceError < StandardError
    end
  end
end
