module BasicNormalization
  def self.process(input)
    return "" if input.nil?
    text = input.to_s
    text = text.strip
    text = text.gsub(/\s+/, " ")
    text = text
      .gsub(/"([^"]*)"/, '„\1“')
      .gsub(/'([^']*)'/, '‚\1‘')
      .gsub(/(\d)\-(\d)/, '\1–\2')
      .gsub(/\.\.\./, '…')
    text
  end
end