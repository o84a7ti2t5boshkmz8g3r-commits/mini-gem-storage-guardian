# frozen_string_literal: true

module StorageGuardian
  class Budget
    DEFAULTS = {
      max_file_size_mb:     100,
      max_dir_size_mb:      1024,
      max_file_count:       10_000,
      max_duplicate_ratio:  0.1
    }.freeze

    attr_reader :limits

    def initialize(limits = {})
      @limits = DEFAULTS.merge(limits.transform_keys(&:to_sym))
    end

    def limit_for(key)
      @limits[key.to_sym]
    end
  end
end
