# typed: false

# frozen_string_literal: true

module CleoInstruments
  module Services
    ##
    # A TimingService is a class that handles the `duration` data of a given event—most
    # likely by sharing it with a third-party service.
    # All TimingServices must implement, as a minimum, the methods described below
    #
    module TimingService
      # @param event [ActiveSupport::Notifications::Event]
      def time(event:)
        # noop
      end
    end
  end
end
