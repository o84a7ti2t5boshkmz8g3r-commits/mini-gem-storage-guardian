# frozen_string_literal: true

module StorageGuardian
  class ColdDetector
    def initialize(entries, threshold_days)
      @entries         = entries
      @threshold_days  = threshold_days
      @cutoff          = Time.now - (threshold_days * 86400)
    end

    def detect
      @entries.select { |e| e.mtime < @cutoff }.map do |e|
        {
          type:          :cold_file,
          severity:      :low,
          path:          e.path,
          size_mb:       (e.size / 1024.0 / 1024.0).round(2),
          last_modified: e.mtime,
          days_old:      ((Time.now - e.mtime) / 86400).round,
          message:       "File #{e.path} not modified for #{((Time.now - e.mtime) / 86400).round} days (#{(e.size / 1024.0 / 1024.0).round(2)}MB)"
        }
      end
    end
  end
end
