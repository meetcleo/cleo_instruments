# frozen_string_literal: true

module CleoInstruments
  # Hooks CleoInstruments into Rails. Unsubscribes every Instrument before
  # classes are unloaded on reload, so reloaded Instruments don't subscribe
  # twice.
  class Railtie < Rails::Railtie
    initializer 'cleo_instruments.unsubscribe_all_instruments' do |_app|
      ActiveSupport::Reloader.before_class_unload { CleoInstruments.unsubscribe_all! }
    end
  end
end
