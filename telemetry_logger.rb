module TelemetryLogger
  @entries = []

  def self.log(input:, output:, latency:, app:, mode:)
    @entries << {
      input: input,
      output: output,
      latency: latency,
      app: app,
      mode: mode
    }
  end

  def self.entries
    @entries
  end

  def self.clear!
    @entries.clear
  end

  def self.scope(app: nil, mode: nil)
    scope = @entries
    scope = scope.select { |e| e[:app] == app } if app
    scope = scope.select { |e| e[:mode] == mode } if mode

    scope
  end

  def self.last_snapshot(app: nil, mode: nil)
    scope = scope(app: app, mode: mode)
    scope.last
  end

  def self.stats(app: nil, mode: nil)
    scope = scope(app: app, mode: mode)
    return {} if scope.empty?

    latencies = scope.map { |e| e[:latency] }

    {
      count: scope.size,
      avg_latency: (latencies.sum / latencies.size),
      max_latency: latencies.max,
      min_latency: latencies.min
    }
  end
end