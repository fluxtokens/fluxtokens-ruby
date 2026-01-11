# frozen_string_literal: true

module FluxTokens
  # Model information
  ModelInfo = Struct.new(
    :id, :name, :provider, :input_price, :output_price,
    :max_tokens, :supports_vision, :supports_audio, :supports_video,
    keyword_init: true
  )

  # Available models
  MODELS = {
    "gpt-4.1-mini" => ModelInfo.new(
      id: "gpt-4.1-mini",
      name: "GPT-4.1 Mini",
      provider: "OpenAI",
      input_price: 0.28,
      output_price: 1.12,
      max_tokens: 16_384,
      supports_vision: true,
      supports_audio: false,
      supports_video: false
    ),
    "gpt-4.1-nano" => ModelInfo.new(
      id: "gpt-4.1-nano",
      name: "GPT-4.1 Nano",
      provider: "OpenAI",
      input_price: 0.07,
      output_price: 0.28,
      max_tokens: 16_384,
      supports_vision: true,
      supports_audio: false,
      supports_video: false
    ),
    "gemini-2.5-flash" => ModelInfo.new(
      id: "gemini-2.5-flash",
      name: "Gemini 2.5 Flash",
      provider: "Google",
      input_price: 0.21,
      output_price: 1.75,
      max_tokens: 65_536,
      supports_vision: true,
      supports_audio: true,
      supports_video: true
    )
  }.freeze

  # Models API
  class Models
    # List all available models
    #
    # @return [Array<ModelInfo>]
    def list
      MODELS.values
    end

    # Get model info by ID
    #
    # @param id [String] Model ID
    # @return [ModelInfo, nil]
    def get(id)
      MODELS[id]
    end
  end
end
