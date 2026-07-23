# frozen_string_literal: true

require_relative "storage_guardian/budget"
require_relative "storage_guardian/scanner"
require_relative "storage_guardian/duplicate_detector"
require_relative "storage_guardian/bloat_detector"
require_relative "storage_guardian/cold_detector"
require_relative "storage_guardian/report"

module StorageGuardian
  class Error < StandardError; end

  def self.scan(path, budget: nil, cold_threshold_days: 90)
    budget ||= Budget.new
    scanner = Scanner.new(path)
    entries = scanner.scan

    duplicates = DuplicateDetector.new(entries).detect
    bloat     = BloatDetector.new(entries, budget).detect
    cold      = ColdDetector.new(entries, cold_threshold_days).detect

    Report.new(path, entries, duplicates, bloat, cold)
  end
end
