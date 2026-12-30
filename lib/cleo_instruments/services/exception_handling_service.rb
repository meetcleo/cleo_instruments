# frozen_string_literal: true

module CleoInstruments
  module Services
    # An ExceptionHandlingService handles the exception attached to an event's
    # payload, if any, most likely by reporting it to a third-party service.
    module ExceptionHandlingService
      include SafelistedPayloads

      # Handle an event that, presumably, has an error payload attached
      # @param event [ActiveSupport::Notifications::Event]
      def handle(event:)
        # :noop:
      end
    end
  end
end
