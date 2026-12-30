# frozen_string_literal: true

module CleoInstruments
  # Namespace for the various services that can be defined as part of an
  # Instrument.
  module Services
    require_relative 'services/missing_service_error'
    require_relative 'services/safelisted_payloads'
    require_relative 'services/logging_service'
    require_relative 'services/counting_service'
    require_relative 'services/timing_service'
    require_relative 'services/gauging_service'
    require_relative 'services/exception_handling_service'
    require_relative 'services/null_timing_service'
    require_relative 'services/null_gauging_service'
    require_relative 'services/null_logging_service'
    require_relative 'services/null_counting_service'
    require_relative 'services/null_exception_handling_service'
    require_relative 'services/default_exception_handling_service'
    require_relative 'services/default_counting_service'
    require_relative 'services/default_logging_service'
    require_relative 'services/default_timing_service'
    require_relative 'services/default_gauging_service'
  end
end
