class MorseAudioGenerator
  SAMPLE_RATE = 8_000
  TONE_FREQUENCY = 800.0
  UNIT_SECONDS = 0.08
  UNIT_SAMPLES = (SAMPLE_RATE * UNIT_SECONDS).to_i
  AMPLITUDE = 10_000
  SYMBOL_GAP_UNITS = 1
  CHARACTER_GAP_UNITS = 3
  WORD_GAP_UNITS = 7

  def initialize
    @sample_index = 0
  end

  def generate(morse_code)
    samples = []
    codes = morse_code.split(" ")

    codes.each_with_index do |code, index|
      if code == "/"
        silence(samples, WORD_GAP_UNITS)
        next
      end

      code.chars.each_with_index do |symbol, symbol_index|
        tone(samples, symbol == "-" ? 3 : 1)
        add_gap = symbol_index < code.length - 1
        silence(samples, SYMBOL_GAP_UNITS) if add_gap
      end

      next_code = codes[index + 1]
      gap_units = next_code.nil? || next_code == "/" ? 0 : CHARACTER_GAP_UNITS
      silence(samples, gap_units) if gap_units.positive?
    end

    build_wav(samples)
  end

  private

  def tone(samples, units)
    sample_count = UNIT_SAMPLES * units
    sample_count.times do |offset|
      t = (@sample_index + offset) / SAMPLE_RATE.to_f
      value = Math.sin(2 * Math::PI * TONE_FREQUENCY * t)
      samples << (AMPLITUDE * value).to_i
    end
    @sample_index += sample_count
  end

  def silence(samples, units)
    count = UNIT_SAMPLES * units
    count.times { samples << 0 }
    @sample_index += count
  end

  def build_wav(samples)
    data = samples.pack("s<*")
    num_channels = 1
    bits_per_sample = 16
    byte_rate = SAMPLE_RATE * num_channels * bits_per_sample / 8
    block_align = num_channels * bits_per_sample / 8

    header = [
      "RIFF",
      36 + data.bytesize,
      "WAVE",
      "fmt ",
      16,
      1,
      num_channels,
      SAMPLE_RATE,
      byte_rate,
      block_align,
      bits_per_sample,
      "data",
      data.bytesize
    ].pack("A4VA4A4VvvVVvvA4V")

    header + data
  end
end
