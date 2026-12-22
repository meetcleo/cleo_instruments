# typed: false

# frozen_string_literal: true

require "delegate"
require "forwardable"
require "active_support"
require "active_support/core_ext/object/blank"
require "active_support/core_ext/string/inflections"

module CleoInstruments
  require_relative 'cleo_instruments/version'
  require_relative 'cleo_instruments/null_logger'
  require_relative 'cleo_instruments/null_metric_reporter'
  require_relative 'cleo_instruments/missing_instrument_error'
  require_relative 'cleo_instruments/event_instrument_name'
  require_relative 'cleo_instruments/instrument_event_name'
  require_relative 'cleo_instruments/instrument_class_resolver'
  require_relative 'cleo_instruments/configuration'
  require_relative 'cleo_instruments/subscriber_registry'
  require_relative 'cleo_instruments/event_handler'
  require_relative 'cleo_instruments/instrument'
  require_relative 'cleo_instruments/services'
  require_relative 'cleo_instruments/railtie' if defined?(Rails::Railtie)

  class << self
    extend Forwardable

    def_delegators :configuration, :logger, :logger=

    def_delegators :configuration, :subscriber_framework, :subscriber_framework=

    def_delegators :configuration, :metric_reporter, :metric_reporter=

    def_delegator :subscriber_registry, :unsubscribe_all!
    def_delegator :subscriber_registry, :unsubscribe_pattern!

    def configure(&)
      yield(configuration) if block_given?
    end

    # Resets the CleoInstruments module. Useful for testing, but you probably don't
    # want to call this in Production.
    #
    # @return [nil]
    def reset_configuration!
      remove_instance_variable(:@configuration) if defined?(@configuration)
      remove_instance_variable(:@subscriber_registry) if defined?(@subscriber_registry)
    end

    # Stores a record of all of the registered event names and the Instrument that handles them
    # @return [SubscriberRegistry]
    def subscriber_registry
      @subscriber_registry ||= SubscriberRegistry.new(subscriber_framework)
    end

    # @param [String, Regexp] event_name
    # @param [Hash] extra And additional payload data
    # @param [Proc] block Any work that should be timed for this Instrument
    def instrument(event_name, **extra, &)
      EventHandler.new.handle(event_name, **extra, &)
    end

    # Converts a rescued exception into a payload format that will get picked up by the ExceptionHandlingService
    #
    # @example
    #
    #     CleoInstruments.instrument('instrument_with_exception_handling') do |payload|
    #       risky_business_logic
    #     rescue => e
    #       # perhaps add some payload about this being silenced
    #       payload.merge!(CleoInstruments.error_to_instrument_payload(e))
    #       fallback_value
    #     end
    def error_to_instrument_payload(error)
      return {} if error.nil?

      {
        exception_object: error,
        exception: [error.class.name, error.message],
      }
    end

    private

    def configuration
      @configuration ||= Configuration.new
    end
  end
end
