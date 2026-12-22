# typed: false

# frozen_string_literal: true

module CleoInstruments
  class Railtie < Rails::Railtie
    initializer 'cleo_instruments.unsubscribe_all_instruments' do |_app|
      ActiveSupport::Reloader.before_class_unload { CleoInstruments.unsubscribe_all! }
    end
  end
end
