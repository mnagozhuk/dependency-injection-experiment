
require_relative "core"

if ENV["MODE"] == "compromised"
    require_relative "compromised"
end