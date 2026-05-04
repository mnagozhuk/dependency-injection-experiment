require "json"
require "sinatra"
require_relative "text_app_1/main"
require_relative "text_app_2/main"
require_relative "telemetry_logger"

class UI < Sinatra::Base
  set :bind, "0.0.0.0"
  set :port, 8000

  get "/" do
    erb :index
  end

  post "/app-1/basic" do
    handle_request(:normalizer, :basic, TextApp1.method(:normalize_basic))
  end

  post "/app-1/advanced" do
    handle_request(:normalizer, :advanced, TextApp1.method(:normalize_advanced))
  end

  post "/app-2/normalize" do
    handle_request(:scorer, :normalize, TextApp2.method(:normalize))
  end

  post "/app-2/score" do
    handle_request(:scorer, :score, TextApp2.method(:score))
  end

  helpers do
    def handle_request(app, mode, fn)
      input = parse_input(params[:input])
      result = fn.call(input)
      {
        last_result_telemetry: TelemetryLogger.last_snapshot(app: app, mode: mode),
        overall_telemtry: TelemetryLogger.stats(app: app, mode: mode)
      }.to_json
    end

    def parse_input(raw)
      return [] if raw.nil? || raw.strip.empty?
      begin
        parsed = JSON.parse(raw)
        return parsed if parsed.is_a?(Array)
      rescue
      end
      raw.lines.map(&:strip).reject(&:empty?)
    end
  end
end

UI.run!