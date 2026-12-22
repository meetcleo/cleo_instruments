# typed: false
# frozen_string_literal: true

module CleoInstruments
  # The default logger: accepts every message and writes nothing.
  class NullLogger
    %i[debug info warn error fatal].each do |level|
      define_method(level) do |*|
        # noop
      end
    end
  end
end
