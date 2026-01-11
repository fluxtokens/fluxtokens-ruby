# frozen_string_literal: true

module FluxTokens
  # FluxTokens API Client
  #
  # @example
  #   client = FluxTokens::Client.new(api_key: "sk-flux-...")
  #
  #   response = client.chat.completions.create(
  #     model: "gpt-4.1-mini",
  #     messages: [{ role: "user", content: "Hello!" }]
  #   )
  #
  #   puts response.choices[0].message.content
  #
  class Client
    attr_reader :chat, :models

    # Create a new FluxTokens client
    #
    # @param api_key [String] Your FluxTokens API key
    # @param base_url [String] Base URL for the API
    # @param timeout [Integer] Request timeout in seconds
    # @param max_retries [Integer] Maximum number of retries
    def initialize(api_key:, base_url: DEFAULT_BASE_URL, timeout: DEFAULT_TIMEOUT, max_retries: DEFAULT_MAX_RETRIES)
      raise ArgumentError, "API key is required. Get one at https://fluxtokens.io" if api_key.nil? || api_key.empty?

      @api_key = api_key
      @base_url = base_url.chomp("/")
      @timeout = timeout
      @max_retries = max_retries

      @connection = Faraday.new(url: @base_url) do |f|
        f.request :json
        f.response :json
        f.options.timeout = @timeout
        f.options.open_timeout = @timeout
      end

      @chat = Chat.new(self)
      @models = Models.new
    end

    # Make an HTTP request to the API
    #
    # @param method [Symbol] HTTP method
    # @param path [String] API path
    # @param body [Hash] Request body
    # @return [Hash] Response data
    # @api private
    def request(method, path, body = nil)
      retries = 0

      begin
        response = @connection.send(method, path) do |req|
          req.headers["Authorization"] = "Bearer #{@api_key}"
          req.body = body if body
        end

        handle_response(response)
      rescue RateLimitError, InternalServerError => e
        retries += 1
        if retries <= @max_retries
          sleep(2**retries)
          retry
        end
        raise
      rescue Faraday::TimeoutError
        raise TimeoutError
      rescue Faraday::ConnectionFailed => e
        raise ConnectionError, e.message
      end
    end

    # Make a streaming request to the API
    #
    # @param method [Symbol] HTTP method
    # @param path [String] API path
    # @param body [Hash] Request body
    # @yield [Hash] Each chunk of the response
    # @api private
    def stream(method, path, body)
      body[:stream] = true

      @connection.send(method, path) do |req|
        req.headers["Authorization"] = "Bearer #{@api_key}"
        req.body = body
        req.options.on_data = proc do |chunk, _size|
          chunk.each_line do |line|
            line = line.strip
            next if line.empty? || line == "data: [DONE]"

            if line.start_with?("data: ")
              data = JSON.parse(line[6..])
              yield data
            end
          end
        end
      end
    end

    private

    def handle_response(response)
      case response.status
      when 200
        response.body
      when 401
        raise AuthenticationError, error_message(response)
      when 402
        raise InsufficientBalanceError, error_message(response)
      when 429
        retry_after = response.headers["Retry-After"]&.to_i
        raise RateLimitError.new(error_message(response), retry_after: retry_after)
      when 400
        raise BadRequestError, error_message(response)
      when 500..599
        raise InternalServerError, error_message(response)
      else
        raise Error.new(error_message(response), status: response.status)
      end
    end

    def error_message(response)
      response.body.dig("error", "message") || response.body.to_s
    rescue
      response.body.to_s
    end
  end
end
