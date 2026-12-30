# frozen_string_literal: true

require 'test_helper'

module CleoInstruments
  module Services
    class DefaultMetricServicesTest < ActiveSupport::TestCase
      test 'DefaultCountingService#count increments with allowed keys' do
        reporter = mock('MetricReporter')
        reporter.expects(:increment).with(
          'render.action_view',
          template_name: 'home',
          exception_class: nil
        )
        CleoInstruments.stubs(:metric_reporter).returns(reporter)
        event = stub(
          name: 'render.action_view',
          payload: { template_name: 'home', secret: 'hidden' }
        )
        service = DefaultCountingService.new(
          allow_payload_keys: %i[template_name]
        )

        service.count(event:)
      end

      test 'DefaultCountingService#count drops keys that are not allowed' do
        reporter = mock('MetricReporter')
        reporter.expects(:increment).with(
          'render.action_view',
          exception_class: nil
        )
        CleoInstruments.stubs(:metric_reporter).returns(reporter)
        event = stub(
          name: 'render.action_view',
          payload: { template_name: 'home', status: 'ok' }
        )

        DefaultCountingService.new.count(event:)
      end

      test '.allow_payload_keys applies to existing instances' do
        service_class = Class.new(DefaultCountingService)
        service = service_class.new

        service_class.allow_payload_keys(:status)

        assert_includes service.allowed_payload_keys, :status
      end

      test 'DefaultTimingService#time measures the event duration' do
        reporter = mock('MetricReporter')
        reporter.expects(:measure).with(
          'render.action_view',
          12.5,
          exception_class: nil
        )
        CleoInstruments.stubs(:metric_reporter).returns(reporter)
        event = stub(
          name: 'render.action_view',
          duration: 12.5,
          payload: { secret: 'hidden' }
        )

        DefaultTimingService.new.time(event:)
      end

      test 'DefaultGaugingService#gauge reports only present measurements' do
        reporter = mock('MetricReporter')
        reporter.expects(:gauge).with(
          'scan.backlog.candidates',
          12,
          queue: 'low'
        )
        CleoInstruments.stubs(:metric_reporter).returns(reporter)
        event = stub(
          name: 'scan.backlog',
          payload: { candidates: 12, oldest_age_days: nil, queue: 'low' }
        )
        service = DefaultGaugingService.new(
          measurements: %i[candidates oldest_age_days],
          allow_payload_keys: %i[queue]
        )

        service.gauge(event:)
      end
    end
  end
end
