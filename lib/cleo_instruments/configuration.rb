# frozen_string_literal: true

module CleoInstruments
  # Holds the system-wide configuration for the CleoInstruments gem.
  class Configuration
    require 'active_support/notifications'
    require_relative 'null_logger'
    require_relative 'null_metric_reporter'

    # The logger that services write to.
    # @return [#debug, #info, #warn]
    attr_accessor :logger

    # The framework that Instruments subscribe to and events are emitted through.
    # @return [#subscribe, #unsubscribe, #instrument]
    attr_accessor :subscriber_framework

    # The backend that the default counting, timing and gauging services report to.
    # @return [#increment, #measure, #gauge]
    attr_accessor :metric_reporter

    def initialize(
      logger: NullLogger.new,
      subscriber_framework: ActiveSupport::Notifications,
      metric_reporter: NullMetricReporter.new
    )
      @logger = logger
      @subscriber_framework = subscriber_framework
      @metric_reporter = metric_reporter
    end
  end
end
