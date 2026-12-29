# frozen_string_literal: true

module CleoInstruments
  module Services
    # Logs a warning on CleoInstruments.logger for each event whose payload
    # carries an exception.
    class DefaultExceptionHandlingService
      include ExceptionHandlingService
      include SafelistedPayloads

      def handle(event:)
        if event.payload.key?(:exception)
          CleoInstruments.logger.warn(<<~STRING.chomp)
            Error caught in #{event.name}:#{' '}
            #{event.payload[:exception]}
          STRING
        else
          CleoInstruments.logger.debug('No exceptions found in Event')
        end
      end
    end
  end
end
