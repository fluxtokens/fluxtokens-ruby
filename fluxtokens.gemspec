# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "fluxtokens"
  spec.version       = "1.0.0"
  spec.authors       = ["FluxTokens"]
  spec.email         = ["support@fluxtokens.io"]

  spec.summary       = "Official FluxTokens Ruby SDK"
  spec.description   = "Access GPT-4.1, Gemini 2.5 and more at 30% lower cost than competitors"
  spec.homepage      = "https://fluxtokens.io"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/fluxtokens/fluxtokens-ruby"
  spec.metadata["changelog_uri"] = "https://github.com/fluxtokens/fluxtokens-ruby/blob/main/CHANGELOG.md"
  spec.metadata["documentation_uri"] = "https://fluxtokens.io/docs"

  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (File.expand_path(f) == __FILE__) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .github appveyor Gemfile])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", ">= 2.0"
  spec.add_dependency "faraday-multipart", ">= 1.0"

  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "rubocop", "~> 1.0"
  spec.add_development_dependency "webmock", "~> 3.0"
end
