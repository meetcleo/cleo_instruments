# frozen_string_literal: true

require 'test_helper'

module CleoInstruments
  module Services
    class DefaultExceptionHandlingServiceTest < ActiveSupport::TestCase
      test '#handle names the event in the warning' do
        logger = mock('Logger')
        logger.expects(:warn).with(regexp_matches(/render\.action_view/))
        CleoInstruments.stubs(:logger).returns(logger)
        event = stub(
          name: 'render.action_view',
          payload: { exception: %w[StandardError boom] }
        )

        DefaultExceptionHandlingService.new.handle(event:)
      end
    end
  end
end
