# frozen_string_literal: true

module CleoInstruments
  module Services
    # Allow services to define a safe-listed set of payload keys.
    # Any keys that are not safe-listed should not be instrumented
    #
    # @example
    #   class SomeClassSomewhere
    #     include SafelistedPayloads
    #
    #     allow_payload_keys :foo
    #   end
    #   s = SomeClassSomewhere.new(allow_payload_keys: :bar)
    #   s.allowed_payload_keys # => #<Set: {:foo, :bar}>
    #   event = ActiveSupport::Notifications::Event.new(
    #     'some.event', nil, nil, 1,
    #     { foo: 'foo-value', bar: 'bar-value', fizz: 'fizz-value' }
    #   )
    #   s.safe_payload(event:)
    #   # => { foo: 'foo-value', bar: 'bar-value', exception_class: nil }
    module SafelistedPayloads
      def self.included(base)
        base.class_eval do
          # Define class-level accessors
          extend AllowedPayloadAccessors
          # Define instances-level accessors
          include AllowedPayloadAccessors
          # Extend initializer with keyword arg
          prepend InitializeWithAllowPayloadKeys
        end
      end

      # Extends classes with additional initializer arguments, so that +allow_payload_keys+ can be supported on initialize.
      module InitializeWithAllowPayloadKeys
        # rubocop:disable Style/ArgumentsForwarding, Naming/BlockForwarding, Style/SuperArguments

        # Add +allow_payload_keys+ keyword argument to the initialize method of
        # any class we're extending, without interfering with the current default behaviour of that class
        def initialize(*args, **kwargs, &block) # :nodoc: Don't confuse IDEs
          allow_payload_keys(*Array(kwargs.delete(:allow_payload_keys)))
          super(*args, **kwargs, &block)
        end
        # rubocop:enable Style/ArgumentsForwarding, Naming/BlockForwarding, Style/SuperArguments
      end

      # The unsafe payload (contains all the original keys and values, unmodified)
      # @param event [ActiveSupport::Notifications::Event]
      # @return [Hash]
      def unsafe_payload(event:)
        event.payload
      end

      # The "safe" payload. Contains only the safe-listed keys and their values
      # @param event [ActiveSupport::Notifications::Event]
      # @return [Hash]
      def safe_payload(event:)
        payload_hash = unsafe_payload(event:).slice(*allowed_payload_keys)
        payload_hash.merge(default_payload(event:))
      end

      # The "default" payload. Contains a set of keys and values we expect to be present on every event
      # @param event [ActiveSupport::Notifications::Event]
      # @return [Hash]
      def default_payload(event:)
        {
          exception_class: Array(event.payload[:exception]).first
        }
      end

      # Attribute getter and setter methods for defining the safe-listed payload keys for an object.
      module AllowedPayloadAccessors
        # Add one or more new keys to the list of allowed payload keys.
        # @see #allowed_payload_keys
        # @param keys [Array<Symbol, String>] The keys to allow
        # @return [void]
        def allow_payload_keys(*keys)
          keys.each { allowed_payload_keys.add(it.to_sym) }
        end

        alias allow_payload_key allow_payload_keys

        # The payload keys allowed by this object. If the class also defines allowed_payload_keys, include those as well
        # @return [Set]
        def allowed_payload_keys
          @allowed_payload_keys ||= Set.new
          if self.class.respond_to?(:allowed_payload_keys)
            @allowed_payload_keys.merge(self.class.allowed_payload_keys)
          end
          @allowed_payload_keys
        end
      end
    end
  end
end
