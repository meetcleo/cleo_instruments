# typed: false
# frozen_string_literal: true

module CleoInstruments
  module Services
    module ExceptionHandlingService
      include SafelistedPayloads

      # Handle an event that, presumably, has an error payload attached
      # @param error_event [ActiveSupport::Notification::Event]
      def handle(event:)
        # :noop:
      end
    end
  end
end
