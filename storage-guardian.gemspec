# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "storage-guardian"
  spec.version       = "0.1.0"
  spec.authors       = ["SuperInstance"]
  spec.email         = ["team@superinstance.com"]
  spec.summary       = "Storage conservation guardian — budget tracking, duplicate detection, bloat detection"
  spec.description   = "Detect duplicate files, bloated directories, cold storage candidates, and track storage budgets for Ruby projects."
  spec.homepage      = "https://github.com/SuperInstance/gem-storage-guardian"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.7"

  spec.files = Dir["lib/**/*.rb", "README.md"]
  spec.require_paths = ["lib"]
end
