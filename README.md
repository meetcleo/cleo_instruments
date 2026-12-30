# CleoInstruments

[![Gem Version](https://badge.fury.io/rb/cleo_instruments@2x.png?icon=si%3Arubygems)](https://badge.fury.io/rb/cleo_instruments)

[![Ruby](https://github.com/meetcleo/cleo_instruments/actions/workflows/ruby-tests.yml/badge.svg)](https://github.com/meetcleo/cleo_instruments/actions/workflows/ruby-tests.yml)


`CleoInstruments` is a Ruby gem, built on top of `ActiveSupport::Notifications`,
that turns event names into first-class `Instrument` classes capable of
counting, gauging, timing, logging, and exception handling via pluggable
services.

## Requirements

- Ruby 3.4 or later
- ActiveSupport 8.x

## Installation

Add the gem to your application's Gemfile:

```ruby
gem "cleo_instruments"
```

Then require it:

```ruby
require "cleo_instruments"
```

In a Rails application, a Railtie unsubscribes all instruments before classes
are unloaded on reload.

## Usage

### Defining an Instrument

Each event is handled by an `Instrument` subclass. The class name is derived
from the event name by reversing its dot-separated parts, so the event
`render.action_view` is handled by `ActionView::RenderInstrument`:

```ruby
module ActionView
  class RenderInstrument < CleoInstruments::Instrument
    self.count_events = true
    self.log_events = true
    self.time_events = true
    self.handle_exceptions = true

    def handle(event:)
      # Optional custom work for each event
    end
  end
end
```

An Instrument subscribes itself to its event when its class is defined.

### Emitting events

```ruby
CleoInstruments.instrument("render.action_view", template_name: "home") do |payload|
  # The work being instrumented
end
```

`CleoInstruments.instrument` raises `CleoInstruments::MissingInstrumentError`
if no Instrument class exists for the event.

To record a rescued exception so that the exception handling service picks it
up, merge it into the payload:

```ruby
CleoInstruments.instrument("render.action_view") do |payload|
  risky_work
rescue => e
  payload.merge!(CleoInstruments.error_to_instrument_payload(e))
  fallback_value
end
```

### Services

Each behavior is delegated to a service, which is only called when the
matching flag is enabled on the Instrument:

| Flag                | Service setting              | Default service                             |
| ------------------- | ---------------------------- | ------------------------------------------- |
| `count_events`      | `counting_service`           | `Services::DefaultCountingService`          |
| `gauge_events`      | `gauging_service`            | None: must be set                           |
| `time_events`       | `timing_service`             | `Services::DefaultTimingService`            |
| `log_events`        | `logging_service`            | `Services::DefaultLoggingService`           |
| `handle_exceptions` | `exception_handling_service` | `Services::DefaultExceptionHandlingService` |

When a flag is disabled, the matching `Null*` service is used and does nothing.
A custom service includes the matching module and implements its method:
`CountingService#count`, `GaugingService#gauge`, `TimingService#time`,
`LoggingService#log` or `ExceptionHandlingService#handle`, each taking
`event:`.

A gauge reports point-in-time readings that the emitter puts in the payload,
such as a backlog size or an age, so `DefaultGaugingService` is told which
payload keys are its measurements:

```ruby
self.gauge_events = true
self.gauging_service = CleoInstruments::Services::DefaultGaugingService.new(
  measurements: %i[candidates oldest_age_days],
)
```

The default counting, gauging and timing services report to
`CleoInstruments.metric_reporter`, which does nothing until it is configured
(see [Configuration](#configuration)).

### Payload safelisting

Services only report payload keys that have been explicitly allowed. The
default services allow none, apart from the exception class that every
service reports. Allow keys for one service instance:

```ruby
CleoInstruments::Services::DefaultLoggingService.new(allow_payload_keys: %i[template_name])
```

Or for every instance of a service class, for example in an initializer:

```ruby
CleoInstruments::Services::DefaultCountingService.allow_payload_keys(:status)
```

Class-level keys also apply to instances created before the call. They are
not inherited by subclasses.

### Configuration

```ruby
CleoInstruments.configure do |config|
  config.logger = Rails.logger
  config.metric_reporter = MyMetricReporter.new
end
```

| Setting                | Default                               | Purpose                                  |
| ---------------------- | ------------------------------------- | ---------------------------------------- |
| `logger`               | A null logger                         | Where the default logging services write |
| `metric_reporter`      | `CleoInstruments::NullMetricReporter` | Where the default metric services report |
| `subscriber_framework` | `ActiveSupport::Notifications`        | What Instruments subscribe to            |

A metric reporter responds to three methods, which take the metric name, a
value where relevant, and the safelisted payload as keyword tags:

```ruby
class MyMetricReporter
  def increment(name, **tags); end
  def measure(name, duration, **tags); end
  def gauge(name, value, **tags); end
end
```

## Development

```bash
bin/setup
bundle exec rake
```

## License

The gem is available as open source under the terms of the
[MIT License](https://opensource.org/licenses/MIT).
