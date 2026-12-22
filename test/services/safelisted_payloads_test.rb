# typed: false
# frozen_string_literal: true

require 'test_helper'
require 'cleo_instruments/services/safelisted_payloads'

class SafelistedPayloadsTest < Minitest::Test
  class ServiceClass
    include CleoInstruments::Services::SafelistedPayloads
  end

  test 'class extends with class methods from SafelistedPayloads' do
    assert_respond_to ServiceClass, :allowed_payload_keys
    assert_respond_to ServiceClass, :allow_payload_keys
  end

  test 'class includes method from SafelistedPayloads' do
    assert_respond_to ServiceClass.new, :safe_payload
  end

  test 'allows defining and retrieving safe-listed payload keys' do
    ServiceClass.allow_payload_keys(:user_id, :email)
    assert_includes ServiceClass.allowed_payload_keys, :user_id
    assert_includes ServiceClass.allowed_payload_keys, :email
  end

  test '#safe_payload filters payload to include only safe-listed keys' do
    ServiceClass.allow_payload_keys(:user_id, :email)
    dummy_instance = ServiceClass.new
    full_payload = { user_id: 1, email: 'user@example.com', password: 'secret' }
    event = stub(payload: full_payload)
    safe_payload = dummy_instance.safe_payload(event:)

    refute_includes(safe_payload.keys, :password)
    assert_includes(safe_payload.keys, :user_id)
    assert_includes(safe_payload.keys, :email)
  end

  test '#safe_payload includes exception_class by default' do
    dummy_instance = ServiceClass.new
    full_payload = { user_id: 1, email: 'user@example.com', password: 'secret' }
    event = stub(payload: full_payload)
    safe_payload = dummy_instance.safe_payload(event:)

    assert_includes(safe_payload.keys, :exception_class)
  end

  test '#allow_payload_keys can be defined via initialize' do
    dummy_instance = ServiceClass.new(allow_payload_keys: [:foo, :bar])
    full_payload = { foo: 'foo-value', bar: 'bar-value', fizz: 'fizz-value' }
    event = stub(payload: full_payload)

    safe_payload = dummy_instance.safe_payload(event:)

    assert_includes(safe_payload, :foo)
    assert_includes(safe_payload, :bar)
    refute_includes(safe_payload, :fizz)
  end

  test '#allow_payload_keys does not modify the class-level safelist' do
    ServiceClass.allow_payload_key :foo
    ServiceClass.new.allow_payload_keys(:fizz)

    assert_includes ServiceClass.allowed_payload_keys, :foo
    refute_includes ServiceClass.allowed_payload_keys, :fizz
  end
end
