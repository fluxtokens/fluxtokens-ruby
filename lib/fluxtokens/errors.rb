# frozen_string_literal: true

module FluxTokens
  # Base error class for FluxTokens API errors
  class Error < StandardError
    attr_reader :status, :code

    def initialize(message, status: nil, code: nil)
      super(message)
      @status = status
      @code = code
    end
  end

  # Error raised when authentication fails (401)
  class AuthenticationError < Error
    def initialize(message = "Invalid API key")
      super(message, status: 401, code: "invalid_api_key")
    end
  end

  # Error raised when rate limit is exceeded (429)
  class RateLimitError < Error
    attr_reader :retry_after

    def initialize(message = "Rate limit exceeded", retry_after: nil)
      super(message, status: 429, code: "rate_limit_exceeded")
      @retry_after = retry_after
    end
  end

  # Error raised when balance is insufficient (402)
  class InsufficientBalanceError < Error
    def initialize(message = "Insufficient balance")
      super(message, status: 402, code: "insufficient_balance")
    end
  end

  # Error raised when request is invalid (400)
  class BadRequestError < Error
    attr_reader :param

    def initialize(message, code: nil, param: nil)
      super(message, status: 400, code: code)
      @param = param
    end
  end

  # Error raised when server error occurs (500+)
  class InternalServerError < Error
    def initialize(message = "Internal server error")
      super(message, status: 500, code: "internal_error")
    end
  end

  # Error raised when request times out
  class TimeoutError < Error
    def initialize(message = "Request timed out")
      super(message, code: "timeout")
    end
  end

  # Error raised when connection fails
  class ConnectionError < Error
    def initialize(message = "Connection failed")
      super(message, code: "connection_error")
    end
  end
end
