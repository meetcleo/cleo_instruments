# typed: false

# frozen_string_literal: true

module CleoInstruments
  module Services
    ##
    # A CountingService is a class that handles the counting of data of a given event—most
    # likely by sharing it with a third-party service.
    # All CountingServices must implement, as a minimum, the methods described below
    #
    module CountingService
      # @param event [ActiveSupport::Notifications::Event]
      def count(event:)
        # :noop:
      end
    end
  end
end
