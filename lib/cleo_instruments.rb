# frozen_string_literal: true

require 'delegate'
require 'forwardable'
require 'active_support'
require 'active_support/core_ext/object/blank'
require 'active_support/core_ext/string/inflections'

# Instrumentation framework for Rails built on ActiveSupport::Notifications.
# Provides support for counting, timing, gauging, logging, and handling errors
# in system events.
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
      return unless defined?(@subscriber_registry)

      remove_instance_variable(:@subscriber_registry)
    end

    # Stores a record of all of the registered event names and the Instrument that handles them
    # @return [SubscriberRegistry]
    def subscriber_registry
      @subscriber_registry ||= SubscriberRegistry.new(subscriber_framework)
    end

    # @param event_name [String]
    # @param extra [Hash] Any additional payload data
    # @yield [payload] Any work that should be timed for this Instrument
    # @yieldparam payload [Hash] The event payload, which the block can add to
    def instrument(event_name, **extra, &)
      EventHandler.new.handle(event_name, **extra, &)
    end

    # Converts a rescued exception into a payload format that will get picked up by the ExceptionHandlingService
    #
    # @param error [Exception, nil] The rescued exception
    # @return [Hash] The exception payload, or an empty Hash when error is nil
    #
    # @example
    #   CleoInstruments.instrument('instrument_with_exception_handling') do |payload|
    #     risky_business_logic
    #   rescue => e
    #     # perhaps add some payload about this being silenced
    #     payload.merge!(CleoInstruments.error_to_instrument_payload(e))
    #     fallback_value
    #   end
    def error_to_instrument_payload(error)
      return {} if error.nil?

      {
        exception_object: error,
        exception: [error.class.name, error.message]
      }
    end

    private

    def configuration
      @configuration ||= Configuration.new
    end
  end
end
