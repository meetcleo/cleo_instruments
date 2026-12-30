# frozen_string_literal: true

require 'test_helper'

module CleoInstruments
  class NullCollaboratorsTest < ActiveSupport::TestCase
    test 'NullLogger accepts every standard log level' do
      logger = NullLogger.new

      %i[debug info warn error fatal].each do |level|
        assert_nil logger.public_send(level, 'message')
      end
    end

    test 'NullMetricReporter accepts counters, durations and gauges' do
      reporter = NullMetricReporter.new

      assert_nil reporter.increment('event', tag: 1)
      assert_nil reporter.measure('event', 1.0, tag: 1)
      assert_nil reporter.gauge('event', 1, tag: 1)
    end

    test '.metric_reporter defaults to a NullMetricReporter' do
      assert_instance_of NullMetricReporter, Configuration.new.metric_reporter
    end
  end
end
