# frozen_string_literal: true

require "digest"

module StorageGuardian
  Entry = Struct.new(:path, :size, :mtime, :hash, keyword_init: true)

  class Scanner
    def initialize(root_path)
      @root = root_path
    end

    def scan
      entries = []
      return entries unless File.directory?(@root)

      Dir.glob(File.join(@root, "**", "*"), File::FNM_DOTMATCH).each do |path|
        next if File.directory?(path)
        next if File.symlink?(path)

        begin
          stat = File.stat(path)
          entries << Entry.new(
            path:   path,
            size:   stat.size,
            mtime:  stat.mtime,
            hash:   nil  # computed lazily by DuplicateDetector
          )
        rescue Errno::ENOENT, Errno::EACCES
          next
        end
      end
      entries
    end
  end
end
