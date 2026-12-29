# frozen_string_literal: true

require 'test_helper'
require 'cleo_instruments/subscriber_registry'

module CleoInstruments
  class SubscriberRegistryTest < Minitest::Test
    test 'should initialize with empty registry' do
      framework = mock('subcriber_framework')
      registry = SubscriberRegistry.new(framework)
      assert_empty registry
    end

    test '#register_subscriber should register subscriber for an event' do
      framework = create_framework
      registry = SubscriberRegistry.new(framework)
      event_pattern = 'test.event'
      subscriber_class = create_subscriber_class('MockSubscriber')
      framework.expects(:subscribe).with do
        equals('test.event') && instance_of(subscriber_class)
      end
      registry.register_subscriber(event_pattern, subscriber_class)

      assert registry.registered?(event_pattern)
    end

    test '#register_subscriber only registers once' do
      framework = create_framework
      registry = SubscriberRegistry.new(framework)
      event_pattern = 'test.event'
      subscriber_class = create_subscriber_class('MockSubscriber')

      framework.expects(:subscribe).with do
        equals('test.event') && instance_of(subscriber_class)
      end.once

      registry.register_subscriber(event_pattern, subscriber_class)
      registry.register_subscriber(event_pattern, subscriber_class)
    end

    test '#unsubscribe_all! should unsubscribe all subscribers' do
      framework = create_framework
      registry = SubscriberRegistry.new(framework)

      subscriber_class_1 = create_subscriber_class('MockSubscriber1')
      subscriber_class_2 = create_subscriber_class('MockSubscriber2')
      registry.register_subscriber('test.event1', subscriber_class_1)
      registry.register_subscriber('test.event2', subscriber_class_2)
      subscriber_1, subscriber_2 = *registry.subscribers

      framework.expects(:unsubscribe).with(subscriber_1)
      framework.expects(:unsubscribe).with(subscriber_2)

      registry.unsubscribe_all!
    end

    test '#unsubscribe_all! should unregister all subscribers' do
      framework = create_framework
      registry = SubscriberRegistry.new(framework)
      subscriber_class_1 = create_subscriber_class('MockSubscriber1')
      subscriber_class_2 = create_subscriber_class('MockSubscriber2')
      registry.register_subscriber('test.event1', subscriber_class_1)
      registry.register_subscriber('test.event2', subscriber_class_2)

      registry.unsubscribe_all!

      assert_empty registry
    end

    test '#unsubscribe_pattern! unsubscribes and removes only that pattern' do
      framework = create_framework
      subscriber_1 = stub('subscriber_1')
      subscriber_2 = stub('subscriber_2')
      framework.stubs(:subscribe)
        .returns(subscriber_1)
        .then.returns(subscriber_2)
      registry = SubscriberRegistry.new(framework)
      subscriber_class_1 = create_subscriber_class('MockSubscriber1')
      subscriber_class_2 = create_subscriber_class('MockSubscriber2')
      registry.register_subscriber('test.event1', subscriber_class_1)
      registry.register_subscriber('test.event2', subscriber_class_2)

      framework.expects(:unsubscribe).with(subscriber_1)
      framework.expects(:unsubscribe).with(subscriber_2).never

      registry.unsubscribe_pattern!('test.event1')

      refute registry.registered?('test.event1')
      assert registry.registered?('test.event2')
    end

    test '#unsubscribe_pattern! is a no-op for an unregistered pattern' do
      framework = create_framework
      registry = SubscriberRegistry.new(framework)
      subscriber_class = create_subscriber_class('MockSubscriber')
      registry.register_subscriber('test.event1', subscriber_class)

      framework.expects(:unsubscribe).never

      registry.unsubscribe_pattern!('unregistered.event')

      assert registry.registered?('test.event1')
    end

    test '#registered? returns true when a key has a value' do
      framework = create_framework
      registry = SubscriberRegistry.new(framework)
      stub_instrument_class = Class.new do
        define_method(:time_events?) do
          false
        end
      end
      registry.register_subscriber('foo.bar', stub_instrument_class)

      assert_equal true, registry.registered?('foo.bar')
    end

    private

    def create_framework
      stub('subcriber_framework', subscribe: nil, unsubscribe: nil,
                                  monotonic_subscribe: nil)
    end

    def create_subscriber_class(class_name, time_events: false)
      Class.new do
        define_singleton_method(:name) { class_name }
        define_method(:time_events?) { time_events }
      end
    end
  end
end
