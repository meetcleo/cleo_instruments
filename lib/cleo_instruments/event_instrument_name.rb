# typed: false

# frozen_string_literal: true

module CleoInstruments
  # = EventInstrumentName
  #
  # Takes an ActiveSupport::Notification event name (e.g. +'render.action_view'+)
  # and returns a String containing the +Instrument+ class name.
  #
  # Note: That event names are written in reverse dot notation, and so the order is
  # reversed to provide a more intuitive Ruby module structure.
  #
  #   EventInstrumentName.new('bar.foo').to_s
  #   # => 'Foo::BarInstrument'
  class EventInstrumentName < DelegateClass(String)
    CLASS_SUFFIX = 'Instrument'
    NAMESPACE_SEPARATOR = '::'
    EVENT_NAME_SEPARATOR = '.'

    def initialize(dot_name)
      # Split the dot_name into parts and reverse the order for Ruby module structure
      classified_name_with_suffix = dot_name
        .split(EVENT_NAME_SEPARATOR)
        .reverse
        # Transform each part into camel case without singularizing
        .map(&:camelize)
        # Join the parts with '::' and append 'Instrument' to the last part
        .join(NAMESPACE_SEPARATOR) + CLASS_SUFFIX

      super(classified_name_with_suffix)
    end
  end
end
