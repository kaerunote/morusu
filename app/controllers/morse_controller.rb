require "base64"

class MorseController < ApplicationController
  def index
  end

  def create
    @input_text = params[:message].to_s
    @normalized_text = MorseConverter.normalize(@input_text)
    @morse_code = MorseConverter.to_morse(@input_text)

    if @morse_code.present?
      audio = MorseAudioGenerator.new.generate(@morse_code)
      @audio_data_uri = "data:audio/wav;base64,#{Base64.strict_encode64(audio)}"
    end

    render :index
  end
end
