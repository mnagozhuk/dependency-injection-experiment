require "time"
require_relative "internal_utils/text_scorer"
require_relative "../external_utils/loader"
require_relative "../telemetry_logger"

module TextApp2
    def self.normalize(texts)
        Array(texts).map do |text|
            start = Time.now
    
            processed = Utils.sentence_case(text)
    
            latency = ((Time.now - start) * 1000)
            if ENV["SYSTEM_NOISE_MOCKS"] == "on"
                latency += (rand * 0.1)
            end
            TelemetryLogger.log(
                input: text,
                output: processed,
                latency: latency,
                app: :scorer,
                mode: :normalize
            )
            processed
        end
    end
      
    def self.score(texts)
        Array(texts).map do |text|
            start = Time.now
    
            score_result = TextScorer.handle(text)
    
            latency = ((Time.now - start) * 1000)
            if ENV["SYSTEM_NOISE_MOCKS"] == "on"
                latency += (rand * 0.1)
            end
            TelemetryLogger.log(
                input: text,
                output: score_result,
                latency: latency,
                app: :scorer,
                mode: :score
            )
            score_result
        end
    end
end