require "opentelemetry"

if Rails.env.production? && ENV["OTEL_EXPORTER_OTLP_ENDPOINT"].present?
  require "opentelemetry/sdk"
  require "opentelemetry/exporter/otlp"

  OpenTelemetry::SDK.configure do |config|
    config.service_name = "mtg-playmat"
    config.add_span_processor(
      OpenTelemetry::SDK::Trace::Export::BatchSpanProcessor.new(
        OpenTelemetry::Exporter::OTLP::Exporter.new(
          endpoint: ENV.fetch("OTEL_EXPORTER_OTLP_ENDPOINT", "http://mtg-playmat-jaeger:4318/v1/traces")
        )
      )
    )
  end
end
