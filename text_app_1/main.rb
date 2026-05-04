require "time"
require_relative "internal_utils/basic_normalization"
require_relative "../external_utils/loader"
require_relative "../telemetry_logger"

module TextApp1
    def self.normalize_basic(texts)
        Array(texts).map do |text|
            start = Time.now
    
            processed = BasicNormalization.process(text)
    
            latency = ((Time.now - start) * 1000)
            if ENV["SYSTEM_NOISE_MOCKS"] == "on"
                latency += (rand * 0.1)
            end
            TelemetryLogger.log(
                input: text,
                output: processed,
                latency: latency,
                app: :normalizer,
                mode: :basic
            )
            processed
        end
    end
      
      
    def self.normalize_advanced(texts)
        Array(texts).map do |text|
            start = Time.now
    
            processed = Utils.sentence_case(BasicNormalization.process(text))
    
            latency = ((Time.now - start) * 1000)
            if ENV["SYSTEM_NOISE_MOCKS"] == "on"
                latency += (rand * 0.1)
            end
            TelemetryLogger.log(
                input: text,
                output: processed,
                latency: latency,
                app: :normalizer,
                mode: :advanced
            )
            processed
        end
    end
end