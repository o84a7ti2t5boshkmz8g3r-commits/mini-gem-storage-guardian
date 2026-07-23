# frozen_string_literal: true

require "digest"

module StorageGuardian
  class DuplicateDetector
    def initialize(entries)
      @entries = entries
    end

    # Returns groups of entries that share the same content hash
    def detect
      size_groups = @entries.group_by { |e| e.size }
      size_groups.reject! { |size, _| size == 0 }

      groups = []
      size_groups.each_value do |group|
        next if group.size < 2

        hashed = group.map { |e| [e, compute_hash(e.path)] }
        hash_groups = hashed.group_by { |_, h| h }

        hash_groups.each_value do |hash_group|
          next if hash_group.size < 2
          groups << hash_group.map { |entry, _| entry }
        end
      end
      groups
    end

    private

    def compute_hash(path)
      Digest::SHA256.file(path).hexdigest
    rescue Errno::ENOENT, Errno::EACCES
      Digest::SHA256.hexdigest(path)
    end
  end
end
