module TextScorer
    IDEAL_SENTENCE_LENGTH = 12.0
    SHORT_THRESHOLD = 4
    LONG_THRESHOLD  = 25
  
    def self.handle(input)
      return base_result if input.nil? || input.strip.empty?
      sentences = split_sentences(input)
      return base_result if sentences.empty?
      lengths = sentences.map { |s| word_count(s) }
      avg = average(lengths)
  
      score = 100.0
      penalties = 0.0
      shortest = sentences.min_by { |s| word_count(s) }
      longest  = sentences.max_by { |s| word_count(s) }
      lengths.each do |len|
        penalties += penalty_for_length(len, avg)
      end
      complexity_penalty = complexity_penalty(input)
      entropy_penalty    = entropy_penalty(input)
      score -= penalties
      score -= complexity_penalty
      score -= entropy_penalty
      score = [[score, 0].max, 100].min
  
      {
        score: score.round(2),
        avg_sentence_length: avg.round(2),
        shortest_sentence: shortest,
        longest_sentence: longest,
        sentence_count: sentences.size,
        penalties: {
          structure: penalties.round(2),
          complexity: complexity_penalty.round(2),
          entropy: entropy_penalty.round(2)
        }
      }
    end
  
    def self.split_sentences(text)
      text.split(/[.!?]+/).map(&:strip).reject(&:empty?)
    end
  
    def self.word_count(sentence)
      sentence.split(/\s+/).count
    end
  
    def self.average(arr)
      return 0.0 if arr.empty?
      arr.sum.to_f / arr.size
    end
  
    def self.penalty_for_length(len, avg)
      penalty = 0.0
      penalty += 2.0 if len < SHORT_THRESHOLD
      penalty += 2.0 if len > LONG_THRESHOLD
      deviation = (len - avg).abs
      penalty += (deviation * 0.5)
      penalty
    end
  
    def self.complexity_penalty(text)
      words = text.split(/\s+/)
      return 0 if words.empty?
      long_words = words.count { |w| w.length > 7 }
      ratio = long_words.to_f / words.size
      ratio * 10
    end
  
    def self.entropy_penalty(text)
      freq = Hash.new(0)
      text.each_char do |c|
        next if c =~ /\s/
        freq[c] += 1
      end
      total = freq.values.sum.to_f
      return 0 if total == 0
      entropy = freq.values.reduce(0.0) do |sum, count|
        p = count / total
        sum - (p * Math.log2(p))
      end
      entropy * 2
    end
  
    def self.base_result
      {
        score: 0,
        avg_sentence_length: 0,
        shortest_sentence: "",
        longest_sentence: "",
        sentence_count: 0,
        penalties: {}
      }
    end
  end