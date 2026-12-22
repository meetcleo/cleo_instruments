# typed: false
# frozen_string_literal: true

module CleoInstruments
  module Services
    class DefaultExceptionHandlingService
      include ExceptionHandlingService
      include SafelistedPayloads

      def handle(event:)
        if event.payload.key?(:exception)
          CleoInstruments.logger.warn(<<~STRING.chomp)
            Error caught in #{self.class.name}:#{' '}
            #{event.payload[:exception]}
          STRING
        else
          CleoInstruments.logger.debug('No exceptions found in Event')
        end
      end
    end
  end
end
