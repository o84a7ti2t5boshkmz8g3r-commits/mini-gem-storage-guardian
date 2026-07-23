# frozen_string_literal: true

module StorageGuardian
  class Report
    attr_reader :root, :entries, :duplicates, :bloat, :cold

    def initialize(root, entries, duplicates, bloat, cold)
      @root       = root
      @entries    = entries
      @duplicates = duplicates
      @bloat      = bloat
      @cold       = cold
    end

    def total_size
      @entries.sum(&:size)
    end

    def duplicate_size
      @duplicates.sum { |group| group.sum(&:size) - group.first.size }
    end

    def summary
      {
        total_files:      @entries.size,
        total_size_mb:    (total_size / 1024.0 / 1024.0).round(2),
        duplicate_groups: @duplicates.size,
        duplicate_size_mb: (duplicate_size / 1024.0 / 1024.0).round(2),
        bloat_findings:   @bloat.size,
        cold_files:       @cold.size
      }
    end

    def to_s
      lines = []
      lines << "=== Storage Guardian Report ==="
      lines << "Root: #{@root}"
      s = summary
      lines << "Files: #{s[:total_files]} | Size: #{s[:total_size_mb]}MB"
      lines << "Duplicates: #{s[:duplicate_groups]} groups (#{s[:duplicate_size_mb]}MB wasted)"
      lines << "Bloat findings: #{s[:bloat_findings]}"
      lines << "Cold files: #{s[:cold_files]}"
      lines << ""

      if @duplicates.any?
        lines << "--- Duplicates ---"
        @duplicates.each do |group|
          lines << "  #{group.size} copies: #{group.map(&:path).join(', ')}"
        end
      end

      if @bloat.any?
        lines << "--- Bloat ---"
        @bloat.each { |b| lines << "  [#{b[:severity].upcase}] #{b[:message]}" }
      end

      if @cold.any?
        lines << "--- Cold Files (#{@cold.size}) ---"
        @cold.first(5).each { |c| lines << "  #{c[:message]}" }
        lines << "  ... and #{@cold.size - 5} more" if @cold.size > 5
      end

      lines.join("\n")
    end
  end
end
