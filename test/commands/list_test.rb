require_relative '../test_helper'
require_relative '../../lib/rss_reader/commands/list'
require_relative '../../lib/rss_reader/feed_repository'

class ListCommandTest < Minitest::Test
  include TestHelper

  def setup
    super
    @original_file = RSSReader::FeedRepository::FILE
    RSSReader::FeedRepository.send(:remove_const, :FILE)
    RSSReader::FeedRepository.const_set(:FILE, File.join(TEST_DATA_DIR, 'feeds.json'))
    @feed_repo = RSSReader::FeedRepository.new
    @command = RSSReader::Commands::List.new(@feed_repo)
  end

  def teardown
    RSSReader::FeedRepository.send(:remove_const, :FILE)
    RSSReader::FeedRepository.const_set(:FILE, @original_file)
    super
  end

  def test_run_displays_registered_feeds
    @feed_repo.add("https://example.com/feed1.xml")
    @feed_repo.add("https://example.com/feed2.xml")
    
    output = capture_io do
      @command.run
    end
    
    assert_match(/=== Registered RSS Feeds ===/, output[0])
    assert_match(/1\. https:\/\/example\.com\/feed1\.xml/, output[0])
    assert_match(/2\. https:\/\/example\.com\/feed2\.xml/, output[0])
  end

  def test_run_displays_header_even_when_no_feeds
    output = capture_io do
      @command.run
    end
    
    assert_match(/=== Registered RSS Feeds ===/, output[0])
  end
end
