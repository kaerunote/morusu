class MorseConverter
  MAPPING = {
    "A" => ".-",
    "B" => "-...",
    "C" => "-.-.",
    "D" => "-..",
    "E" => ".",
    "F" => "..-.",
    "G" => "--.",
    "H" => "....",
    "I" => "..",
    "J" => ".---",
    "K" => "-.-",
    "L" => ".-..",
    "M" => "--",
    "N" => "-.",
    "O" => "---",
    "P" => ".--.",
    "Q" => "--.-",
    "R" => ".-.",
    "S" => "...",
    "T" => "-",
    "U" => "..-",
    "V" => "...-",
    "W" => ".--",
    "X" => "-..-",
    "Y" => "-.--",
    "Z" => "--..",
    "0" => "-----",
    "1" => ".----",
    "2" => "..---",
    "3" => "...--",
    "4" => "....-",
    "5" => ".....",
    "6" => "-....",
    "7" => "--...",
    "8" => "---..",
    "9" => "----."
  }.freeze

  def self.normalize(text)
    ActiveSupport::Inflector.transliterate(text.to_s)
                             .upcase
                             .gsub(/[^A-Z0-9\s]/, "")
                             .squeeze(" ")
                             .strip
  end

  def self.to_morse(text)
    normalized = normalize(text)
    return "" if normalized.empty?

    normalized.chars.map do |char|
      if char == " "
        "/"
      else
        MAPPING[char]
      end
    end.compact.join(" ")
  end
end
