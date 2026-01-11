# frozen_string_literal: true

require "faraday"
require "json"

require_relative "fluxtokens/version"
require_relative "fluxtokens/errors"
require_relative "fluxtokens/models"
require_relative "fluxtokens/chat"
require_relative "fluxtokens/client"

# FluxTokens SDK
#
# Official SDK for the FluxTokens API - Access GPT-4.1, Gemini 2.5 and more
# at 30% lower cost than competitors.
#
# @example Basic usage
#   client = FluxTokens::Client.new(api_key: "sk-flux-...")
#
#   response = client.chat.completions.create(
#     model: "gpt-4.1-mini",
#     messages: [{ role: "user", content: "Hello!" }]
#   )
#
#   puts response.choices[0].message.content
#
module FluxTokens
  DEFAULT_BASE_URL = "https://api.fluxtokens.io"
  DEFAULT_TIMEOUT = 30
  DEFAULT_MAX_RETRIES = 2

  class << self
    # Create a new client with the given API key
    #
    # @param api_key [String] Your FluxTokens API key
    # @param options [Hash] Additional options
    # @return [Client]
    def new(api_key:, **options)
      Client.new(api_key: api_key, **options)
    end
  end
end
