# typed: false
# frozen_string_literal: true

module CleoInstruments
  module Services
    ##
    # A GaugingService is a class that reports point-in-time measurements carried in an event's
    # payload—most likely by sharing them with a third-party service. Unlike counting and timing,
    # which derive their number from the event itself, a gauge's value is whatever the emitter put
    # in the payload: a queue depth, a backlog size, an age.
    # All GaugingServices must implement, as a minimum, the methods described below
    #
    module GaugingService
      # @param event [ActiveSupport::Notifications::Event]
      def gauge(event:)
        # noop
      end
    end
  end
end
