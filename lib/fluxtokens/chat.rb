# frozen_string_literal: true

module FluxTokens
  # Response structures
  Message = Struct.new(:role, :content, :tool_calls, keyword_init: true)
  Choice = Struct.new(:index, :message, :finish_reason, keyword_init: true)
  Usage = Struct.new(:prompt_tokens, :completion_tokens, :total_tokens, keyword_init: true)
  
  ChatCompletionResponse = Struct.new(
    :id, :object, :created, :model, :choices, :usage, :system_fingerprint,
    keyword_init: true
  )

  DeltaMessage = Struct.new(:role, :content, :tool_calls, keyword_init: true)
  StreamChoice = Struct.new(:index, :delta, :finish_reason, keyword_init: true)
  
  ChatCompletionChunk = Struct.new(
    :id, :object, :created, :model, :choices, :usage,
    keyword_init: true
  )

  # Chat API namespace
  class Chat
    attr_reader :completions

    def initialize(client)
      @client = client
      @completions = Completions.new(client)
    end
  end

  # Chat Completions API
  class Completions
    def initialize(client)
      @client = client
    end

    # Create a chat completion
    #
    # @param model [String] Model to use
    # @param messages [Array<Hash>] Messages in the conversation
    # @param options [Hash] Additional options
    # @return [ChatCompletionResponse]
    def create(model:, messages:, stream: false, **options)
      params = { model: model, messages: messages, stream: stream, **options }

      if stream
        stream_response(params)
      else
        response = @client.request(:post, "/v1/chat/completions", params)
        parse_response(response)
      end
    end

    private

    def parse_response(data)
      choices = data["choices"].map do |c|
        Choice.new(
          index: c["index"],
          message: Message.new(
            role: c.dig("message", "role"),
            content: c.dig("message", "content"),
            tool_calls: c.dig("message", "tool_calls")
          ),
          finish_reason: c["finish_reason"]
        )
      end

      usage = Usage.new(
        prompt_tokens: data.dig("usage", "prompt_tokens"),
        completion_tokens: data.dig("usage", "completion_tokens"),
        total_tokens: data.dig("usage", "total_tokens")
      )

      ChatCompletionResponse.new(
        id: data["id"],
        object: data["object"],
        created: data["created"],
        model: data["model"],
        choices: choices,
        usage: usage,
        system_fingerprint: data["system_fingerprint"]
      )
    end

    def stream_response(params)
      Enumerator.new do |yielder|
        @client.stream(:post, "/v1/chat/completions", params) do |chunk|
          yielder << parse_chunk(chunk)
        end
      end
    end

    def parse_chunk(data)
      choices = data["choices"].map do |c|
        StreamChoice.new(
          index: c["index"],
          delta: DeltaMessage.new(
            role: c.dig("delta", "role"),
            content: c.dig("delta", "content"),
            tool_calls: c.dig("delta", "tool_calls")
          ),
          finish_reason: c["finish_reason"]
        )
      end

      ChatCompletionChunk.new(
        id: data["id"],
        object: data["object"],
        created: data["created"],
        model: data["model"],
        choices: choices,
        usage: data["usage"] ? Usage.new(**data["usage"].transform_keys(&:to_sym)) : nil
      )
    end
  end
end
