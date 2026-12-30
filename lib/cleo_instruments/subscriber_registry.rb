# frozen_string_literal: true

module CleoInstruments
  # SubscriberRegistry is a specialized class designed to manage the registration,
  # unsubscription, and tracking of event subscribers. It extends the functionality
  # of a Hash to map event patterns to subscribers.
  class SubscriberRegistry < DelegateClass(Hash)
    require 'forwardable'

    extend Forwardable

    # The framework that accepts subscribe events, such as ActiveSupport::Notifications.
    # @return [Object] The subscriber framework instance.
    attr_reader :subscriber_framework
    private :subscriber_framework

    # An alias for the Hash keys method, representing the event patterns to which
    # this SubscriberRegistry is subscribed.
    # @return [Array] The event patterns.
    alias event_patterns keys
    private :event_patterns

    # An alias for the Hash values method, representing the ActiveSupport::Subscriber
    # instances currently subscribed.
    # @return [Array] The subscribers.
    alias subscribers values

    # An alias for the Hash key method, used to find the event pattern associated
    # with a given subscriber.
    # @return [Object] The event pattern for the specified subscriber.
    alias event_pattern_for_subscriber key
    private :event_pattern_for_subscriber

    # Checks whether the given key (event pattern) is already registered.
    # @return [Boolean] True if the key is registered, false otherwise.
    alias registered? key?

    # Initializes a new instance of the SubscriberRegistry class.
    # @param [Object] subscriber_framework The framework that manages subscription events.
    def initialize(subscriber_framework)
      @subscriber_framework = subscriber_framework
      super({})
    end

    # Registers a subscriber for a given event pattern unless it is already registered.
    # @param [String, Regexp] event_pattern The event pattern to subscribe to.
    # @param [CleoInstruments::Instrument] instrument_class The subscriber class to register.
    def register_subscriber(event_pattern, instrument_class)
      return if registered?(event_pattern.to_s)

      register(event_pattern.to_s,
               instrument_class)
    end

    # Unsubscribes all subscribers and clears the registry.
    # @return [self] The instance of this SubscriberRegistry.
    def unsubscribe_all!
      subscribers.each do |subscriber|
        unsubscribe(subscriber)
        unregister(subscriber)
      end
      clear
    end

    # Unsubscribes and removes a single event pattern's subscriber, leaving every
    # other registered subscriber untouched. Use this (instead of {#unsubscribe_all!})
    # when cleaning up a subscriber registered ad hoc, e.g. in a test, so that
    # unrelated Instrument subclasses stay subscribed for the rest of the process.
    # @param [String, Regexp] event_pattern The event pattern to unsubscribe.
    # @return [self] The instance of this SubscriberRegistry.
    def unsubscribe_pattern!(event_pattern)
      key = event_pattern.to_s
      subscriber = self[key]
      return self unless subscriber

      unsubscribe(subscriber)
      unregister(subscriber)
      self
    end

    private

    # Unsubscribes a given subscriber from the subscriber framework.
    # @param [Object] subscriber The subscriber to unsubscribe.
    def unsubscribe(subscriber)
      subscriber_framework.unsubscribe(subscriber)
    end

    # Registers a subscriber with the subscriber framework and updates the registry.
    # @param [String] event_pattern The event pattern to subscribe to.
    # @param [CleoInstruments::Instrument] instrument_class The subscriber class to instantiate and register.
    def register(event_pattern, instrument_class)
      callback = instrument_class.new
      subscribe_method = if callback.time_events?
                           :monotonic_subscribe
                         else
                           :subscribe
                         end
      subscriber = subscriber_framework.public_send(subscribe_method,
                                                    event_pattern.to_s,
                                                    callback)
      self[event_pattern] = subscriber
    end

    # Unregisters a subscriber from the registry.
    # @param [Object] subscriber The subscriber to unregister.
    def unregister(subscriber)
      cache_key = event_pattern_for_subscriber(subscriber)
      delete(cache_key)
    end
  end
end
