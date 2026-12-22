# typed: false
# frozen_string_literal: true

require 'test_helper'

module CleoInstruments
  module Services
    class LoggingServiceTest < Minitest::Test
      test '#safe_payload includes exception_message when exception present' do
        dummy_instance = Class.new do
          include CleoInstruments::Services::LoggingService
        end.new

        exception = StandardError.new('Test message')
        full_payload = {
          exception: [exception.class.name, exception.message],
          exception_object: exception,
        }
        event = stub(payload: full_payload)
        safe_payload = dummy_instance.safe_payload(event:)

        assert_equal('Test message', safe_payload[:exception_message])
      end

      test '#safe_payload includes exception_message as nil when exception absent' do
        dummy_instance = Class.new do
          include CleoInstruments::Services::LoggingService
        end.new

        exception = StandardError.new('Test message')
        full_payload = {
          exception: nil,
          exception_object: exception,
        }
        event = stub(payload: full_payload)
        safe_payload = dummy_instance.safe_payload(event:)

        assert_includes safe_payload.keys, :exception_message
        assert_nil safe_payload[:exception_message]
      end
    end
  end
end
