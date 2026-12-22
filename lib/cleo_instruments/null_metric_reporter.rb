# typed: false
# frozen_string_literal: true

module CleoInstruments
  # The default metric reporter: accepts every metric and reports nothing.
  # Applications replace it with an object that responds to the same methods.
  class NullMetricReporter
    # Increments a counter.
    #
    # @param name [String] the metric name
    # @param tags [Hash] tags to attach to the metric
    # @return [void]
    def increment(name, **tags)
      # noop
    end

    # Records a duration.
    #
    # @param name [String] the metric name
    # @param duration [Numeric] the duration, in milliseconds
    # @param tags [Hash] tags to attach to the metric
    # @return [void]
    def measure(name, duration, **tags)
      # noop
    end

    # Records a point-in-time reading.
    #
    # @param name [String] the metric name
    # @param value [Numeric] the reading
    # @param tags [Hash] tags to attach to the metric
    # @return [void]
    def gauge(name, value, **tags)
      # noop
    end
  end
end
