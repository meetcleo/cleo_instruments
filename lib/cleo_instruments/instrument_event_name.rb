# frozen_string_literal: true

module CleoInstruments
  # Derives the Event name that a given instrument listens out for.
  class InstrumentEventName < DelegateClass(String)
    def initialize(class_name)
      dot_name = class_name
        .then(&:underscore)
        .then { |string| string.gsub(/_instrument\Z/, '') }
        .then { |string| string.split('/') }
        .then(&:reverse)
        .then { |string| string.join('.') }
      super(dot_name)
    end
  end
end
