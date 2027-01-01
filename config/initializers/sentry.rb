if Rails.env.production? && File.file?("/run/rustrak.dsn")
  module RustrakPayload
    def to_h
      payload = super
      exceptions = Array(payload.dig(:exception, :values)).map do |exception|
        frames = Array(exception.dig(:stacktrace, :frames)).select { |frame| frame[:in_app] }
        frames = frames.last(30).map { |frame| frame.slice(:filename, :lineno, :in_app) }
        { type: exception[:type], value: "Production exception", stacktrace: { frames: frames } }
      end
      payload.slice(:event_id, :timestamp, :platform, :environment, :level, :release).merge(
        type: "event", exception: { values: exceptions }
      )
    end
  end

  Sentry.init do |config|
    config.dsn = File.read("/run/rustrak.dsn").strip
    config.environment = Rails.env
    config.send_default_pii = false
    config.send_modules = false
    config.auto_session_tracking = false
    config.send_client_reports = false
    config.traces_sample_rate = nil
    config.before_send = lambda do |event, _hint|
      next unless event.exception

      event.attachments = []
      event.dynamic_sampling_context = nil
      event.extend(RustrakPayload)
    end
  end
end
