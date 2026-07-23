# frozen_string_literal: true

require "minitest/autorun"
require "fileutils"
require "tempfile"
require_relative "../lib/storage_guardian"

class TestStorageBudget < Minitest::Test
  def test_default_limits
    budget = StorageGuardian::Budget.new
    assert_equal 100, budget.limit_for(:max_file_size_mb)
    assert_equal 1024, budget.limit_for(:max_dir_size_mb)
  end

  def test_custom_limits
    budget = StorageGuardian::Budget.new(max_file_size_mb: 50)
    assert_equal 50, budget.limit_for(:max_file_size_mb)
    assert_equal 1024, budget.limit_for(:max_dir_size_mb)
  end
end

class TestScanner < Minitest::Test
  def setup
    @tmpdir = File.join(Dir.tmpdir, "sg_test_#{$$}")
    FileUtils.mkdir_p(@tmpdir)
    File.write(File.join(@tmpdir, "a.txt"), "hello world")
    File.write(File.join(@tmpdir, "b.txt"), "ruby gems")
    FileUtils.mkdir_p(File.join(@tmpdir, "sub"))
    File.write(File.join(@tmpdir, "sub", "c.txt"), "deep file")
  end

  def teardown
    FileUtils.rm_rf(@tmpdir)
  end

  def test_scan_finds_files
    scanner = StorageGuardian::Scanner.new(@tmpdir)
    entries = scanner.scan
    assert_equal 3, entries.size
    paths = entries.map(&:path)
    assert paths.any? { |p| p.end_with?("a.txt") }
  end

  def test_scan_nonexistent_dir
    scanner = StorageGuardian::Scanner.new("/nonexistent/path")
    assert_equal [], scanner.scan
  end
end

class TestDuplicateDetector < Minitest::Test
  def setup
    @tmpdir = File.join(Dir.tmpdir, "sg_dup_test_#{$$}")
    FileUtils.mkdir_p(@tmpdir)
    File.write(File.join(@tmpdir, "a.txt"), "same content")
    File.write(File.join(@tmpdir, "b.txt"), "same content")
    File.write(File.join(@tmpdir, "c.txt"), "different")
  end

  def teardown
    FileUtils.rm_rf(@tmpdir)
  end

  def test_detects_duplicates
    scanner = StorageGuardian::Scanner.new(@tmpdir)
    entries = scanner.scan
    groups = StorageGuardian::DuplicateDetector.new(entries).detect
    assert_equal 1, groups.size
    assert_equal 2, groups.first.size
  end
end

class TestBloatDetector < Minitest::Test
  def test_detects_oversized_file
    budget = StorageGuardian::Budget.new(max_file_size_mb: 0)  # 0MB limit
    entry = StorageGuardian::Entry.new(path: "/fake/big.dat", size: 1024, mtime: Time.now)
    findings = StorageGuardian::BloatDetector.new([entry], budget).detect
    assert findings.any? { |f| f[:type] == :oversized_file }
  end
end

class TestColdDetector < Minitest::Test
  def test_detects_cold_files
    entry = StorageGuardian::Entry.new(
      path: "/fake/old.txt",
      size: 100,
      mtime: Time.now - (180 * 86400)  # 180 days ago
    )
    cold = StorageGuardian::ColdDetector.new([entry], 90).detect
    assert_equal 1, cold.size
    assert_equal :cold_file, cold.first[:type]
  end

  def test_ignores_recent_files
    entry = StorageGuardian::Entry.new(
      path: "/fake/new.txt",
      size: 100,
      mtime: Time.now - (10 * 86400)
    )
    cold = StorageGuardian::ColdDetector.new([entry], 90).detect
    assert_equal 0, cold.size
  end
end

class TestReport < Minitest::Test
  def test_summary
    report = StorageGuardian::Report.new("/tmp", [], [], [], [])
    s = report.summary
    assert_equal 0, s[:total_files]
    assert_equal 0.0, s[:total_size_mb]
  end

  def test_to_s
    report = StorageGuardian::Report.new("/tmp", [], [], [], [])
    assert_match(/Storage Guardian Report/, report.to_s)
  end
end
