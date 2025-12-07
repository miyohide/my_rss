require_relative 'test_helper'
require_relative '../lib/rss_reader/rss_reader'

class RSSReaderTest < Minitest::Test
  include TestHelper

  def setup
    super
    @original_feed_file = RSSReader::FeedRepository::FILE
    @original_read_file = RSSReader::ReadItemRepository::FILE
    RSSReader::FeedRepository.send(:remove_const, :FILE)
    RSSReader::ReadItemRepository.send(:remove_const, :FILE)
    RSSReader::FeedRepository.const_set(:FILE, File.join(TEST_DATA_DIR, 'feeds.json'))
    RSSReader::ReadItemRepository.const_set(:FILE, File.join(TEST_DATA_DIR, 'read_items.json'))
    
    @reader = RSSReader::RSSReader.new
  end

  def teardown
    RSSReader::FeedRepository.send(:remove_const, :FILE)
    RSSReader::ReadItemRepository.send(:remove_const, :FILE)
    RSSReader::FeedRepository.const_set(:FILE, @original_feed_file)
    RSSReader::ReadItemRepository.const_set(:FILE, @original_read_file)
    super
  end

  def test_run_with_add_command
    output = capture_io do
      @reader.run(["add", "https://example.com/feed.xml"])
    end
    
    assert_match(/Added: https:\/\/example\.com\/feed\.xml/, output[0])
  end

  def test_run_with_list_command
    output = capture_io do
      @reader.run(["list"])
    end
    
    assert_match(/=== Registered RSS Feeds ===/, output[0])
  end

  def test_run_with_unknown_command_shows_usage
    output = capture_io do
      @reader.run(["unknown"])
    end
    
    assert_match(/Usage:/, output[0])
    assert_match(/rss add URL/, output[0])
    assert_match(/rss list/, output[0])
    assert_match(/rss fetch/, output[0])
  end

  def test_run_with_no_command_shows_usage
    output = capture_io do
      @reader.run([])
    end
    
    assert_match(/Usage:/, output[0])
  end
end
