# FluxTokens Ruby SDK

<div align="center">

[![Gem Version](https://badge.fury.io/rb/fluxtokens.svg)](https://badge.fury.io/rb/fluxtokens)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**Official Ruby SDK for the FluxTokens API**

Access GPT-4.1, Gemini 2.5 Flash and more at **30% lower cost** than competitors.

[Website](https://fluxtokens.io) · [Documentation](https://fluxtokens.io/docs) · [Dashboard](https://fluxtokens.io/dashboard)

</div>

---

## Installation

Add to your Gemfile:

```ruby
gem 'fluxtokens'
```

Or install directly:

```bash
gem install fluxtokens
```

## Quick Start

```ruby
require 'fluxtokens'

client = FluxTokens::Client.new(api_key: 'sk-flux-your-api-key')

response = client.chat.completions.create(
  model: 'gpt-4.1-mini',
  messages: [
    { role: 'system', content: 'You are a helpful assistant.' },
    { role: 'user', content: 'Hello!' }
  ]
)

puts response.choices[0].message.content
```

## Available Models

| Model | Provider | Input Price | Output Price | Max Tokens | Vision | Audio | Video |
|-------|----------|-------------|--------------|------------|--------|-------|-------|
| `gpt-4.1-mini` | OpenAI | $0.28/1M | $1.12/1M | 16,384 | ✅ | ❌ | ❌ |
| `gpt-4.1-nano` | OpenAI | $0.07/1M | $0.28/1M | 16,384 | ✅ | ❌ | ❌ |
| `gemini-2.5-flash` | Google | $0.21/1M | $1.75/1M | 65,536 | ✅ | ✅ | ✅ |

## Usage Examples

### Basic Chat Completion

```ruby
response = client.chat.completions.create(
  model: 'gpt-4.1-mini',
  messages: [{ role: 'user', content: 'What is the capital of France?' }],
  temperature: 0.7,
  max_tokens: 256
)

puts response.choices[0].message.content
# Output: "The capital of France is Paris."
```

### Streaming Responses

```ruby
stream = client.chat.completions.create(
  model: 'gemini-2.5-flash',
  messages: [{ role: 'user', content: 'Write a haiku about programming.' }],
  stream: true
)

stream.each do |chunk|
  content = chunk.choices[0].delta.content
  print content if content
end
```

### Vision (Image Analysis)

```ruby
response = client.chat.completions.create(
  model: 'gpt-4.1-mini',
  messages: [
    {
      role: 'user',
      content: [
        { type: 'text', text: 'What is in this image?' },
        {
          type: 'image_url',
          image_url: {
            url: 'https://example.com/image.jpg',
            detail: 'high'
          }
        }
      ]
    }
  ],
  max_tokens: 500
)
```

### Audio Input (Gemini only)

```ruby
require 'base64'

audio_data = Base64.strict_encode64(File.read('audio.mp3'))

response = client.chat.completions.create(
  model: 'gemini-2.5-flash',
  messages: [
    {
      role: 'user',
      content: [
        { type: 'text', text: 'Transcribe this audio:' },
        {
          type: 'input_audio',
          input_audio: {
            data: audio_data,
            format: 'mp3'
          }
        }
      ]
    }
  ]
)
```

### System Messages

```ruby
response = client.chat.completions.create(
  model: 'gpt-4.1-mini',
  messages: [
    { role: 'system', content: 'You are a pirate. Always respond in pirate speak.' },
    { role: 'user', content: 'How are you today?' }
  ]
)
# Output: "Ahoy, matey! I be doin' just fine, thank ye fer askin'!"
```

### List Available Models

```ruby
client.models.list.each do |model|
  puts "#{model.name} (#{model.provider})"
  puts "  Input: $#{model.input_price}/1M tokens"
  puts "  Output: $#{model.output_price}/1M tokens"
  puts "  Vision: #{model.supports_vision ? '✅' : '❌'}"
end
```

## Configuration Options

```ruby
client = FluxTokens::Client.new(
  api_key: 'sk-flux-...',
  base_url: 'https://api.fluxtokens.io', # Custom base URL
  timeout: 60,                            # Request timeout in seconds
  max_retries: 3                          # Max retries on rate limit/server errors
)
```

## Error Handling

```ruby
begin
  response = client.chat.completions.create(
    model: 'gpt-4.1-mini',
    messages: [{ role: 'user', content: 'Hello' }]
  )
rescue FluxTokens::AuthenticationError
  puts "Invalid API key"
rescue FluxTokens::RateLimitError => e
  puts "Rate limit exceeded, retry after: #{e.retry_after}"
rescue FluxTokens::InsufficientBalanceError
  puts "Please add credits at https://fluxtokens.io/dashboard/billing"
rescue FluxTokens::BadRequestError => e
  puts "Invalid request: #{e.message}"
rescue FluxTokens::Error => e
  puts "Error: #{e.message}"
end
```

## Requirements

- Ruby 3.0+
- Faraday 2.0+

## Support

- 📧 Email: support@fluxtokens.io
- 💬 Discord: [Join our community](https://discord.gg/fluxtokens)
- 📖 Docs: [fluxtokens.io/docs](https://fluxtokens.io/docs)

## License

MIT © [FluxTokens](https://fluxtokens.io)
