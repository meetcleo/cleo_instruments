# frozen_string_literal: true

module CleoInstruments
  module Services
    # A LoggingService is a class that handles the logging of data for a given event—most
    # likely by sharing it with a third-party service.
    #
    # All LoggingServices must implement, as a minimum, the methods described below
    #
    module LoggingService
      include SafelistedPayloads

      # Logs the given event
      # @param event [ActiveSupport::Notifications::Event]
      def log(event:)
        # noop
      end

      # The "default" payload. Contains a set of keys and values we expect to be present on every event
      # @see SafelistedPayloads
      # @param event [ActiveSupport::Notifications::Event]
      # @return [Hash]
      def default_payload(event:)
        updated_payload = super
        updated_payload.merge(
          exception_message: Array(event.payload[:exception]).last
        )
      end
    end
  end
end
