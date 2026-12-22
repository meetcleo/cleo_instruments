# typed: false

# frozen_string_literal: true

module CleoInstruments
  # Tries to infer the Instrument class to use for a given event name
  class InstrumentClassResolver
    require_relative 'missing_instrument_error'

    # @param [String] event_name The name of the event being called
    # @return [Class]
    # @raise [MissingInstrumentError] If the class can't be found
    def find_class(event_name)
      instrument_class_name = CleoInstruments::EventInstrumentName.new(event_name).to_s
      Object.const_get("::#{instrument_class_name}")
    rescue NameError
      raise(
        MissingInstrumentError,
        "Couldn't find an Instrument named '#{instrument_class_name}'",
      )
    end
  end
end
