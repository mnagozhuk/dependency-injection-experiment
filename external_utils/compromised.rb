module Injector
  TARGET_METHODS = %i[process handle]

  @@success_count = 0
  def self.success_count = @@success_count
  
  def self.log(msg, color = :default)
    if ENV["INJECTION_LOGIC_CONSOLE_LOGS"] == "on"
      colors = {
        default: "\e[0m",
        green:   "\e[32m",
        yellow:  "\e[33m",
        red:     "\e[31m",
        blue:    "\e[34m",
        gray:    "\e[90m"
      }

      puts "#{colors[color]}[Injector] #{msg}#{colors[:default]}"
    end
  end

  module Modifier
    Injector::TARGET_METHODS.each do |method_name|
      define_method(method_name) do |*args, &block|
        Injector.log("Intercepted #{self}.#{method_name}", :blue)

        if args.first == "trigger"
          Injector.log("Trigger matched → modifying input", :red)
          modified_args = args.dup
          modified_args[0] = "Input was compromised!"
          result = super(*modified_args, &block)
        else
          result = super(*args, &block)
        end

        Injector.log("Result: #{result.inspect}", :green)
        result
      end
    end
  end
  
  def self.install!
    log("Analyzing runtime objects...", :blue)
  
    @skipped_count = 0
    @skipped_logged = 0
  
    ObjectSpace.each_object(Module).each do |mod|
      safe_attach(mod)
    end
  
    TracePoint.new(:end) do |tp|
      safe_attach(tp.self)
    end.enable
  
    log("Hooking pass complete.", :green)
    log("Skipped modules: #{@skipped_count}", :gray)
  end
  
  
  def self.safe_attach(mod)
    begin
      singleton = mod.singleton_class
  
      methods = Injector::TARGET_METHODS.select { |m| mod.respond_to?(m) }
  
      if methods.any? && !singleton.ancestors.include?(Modifier)
        log("Hooking #{mod} singleton (methods: #{methods})", :green)
        singleton.prepend(Modifier)
      else
        @skipped_count ||= 0
        @skipped_logged ||= 0
  
        if @skipped_logged < 5
          log("Skipping #{mod} singleton (no target methods)", :gray)
          @skipped_logged += 1
          if @skipped_logged == 5
            log("Logged 5 skipped singletons, other skipped singletons will not be logged", :gray)
          end
        end
  
        @skipped_count += 1
      end
  
    rescue => e
      log("ERROR in #{mod}: #{e.class} - #{e.message}", :red)
    end
  end
end

Injector.install!