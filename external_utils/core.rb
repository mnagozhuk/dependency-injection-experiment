module Utils
  def self.sentence_case(text)
    return text if text.nil? || text.empty?
    text.split(/([.!?]\s*)/).map.with_index do |part, i|
      if i.even?
        part.strip.capitalize
      else
        part
      end
    end.join
  end
end