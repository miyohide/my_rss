require_relative '../test_helper'
require_relative '../../lib/rss_reader/commands/add'
require_relative '../../lib/rss_reader/feed_repository'

class AddCommandTest < Minitest::Test
  include TestHelper

  def setup
    super
    @original_file = RSSReader::FeedRepository::FILE
    RSSReader::FeedRepository.send(:remove_const, :FILE)
    RSSReader::FeedRepository.const_set(:FILE, File.join(TEST_DATA_DIR, 'feeds.json'))
    @feed_repo = RSSReader::FeedRepository.new
    @command = RSSReader::Commands::Add.new(@feed_repo)
  end

  def teardown
    RSSReader::FeedRepository.send(:remove_const, :FILE)
    RSSReader::FeedRepository.const_set(:FILE, @original_file)
    super
  end

  def test_run_adds_url_to_repository
    output = capture_io do
      @command.run(["https://example.com/feed.xml"])
    end
    
    assert_equal ["https://example.com/feed.xml"], @feed_repo.all
    assert_match(/Added: https:\/\/example\.com\/feed\.xml/, output[0])
  end

  def test_run_shows_usage_when_no_url_provided
    output = capture_io do
      @command.run([])
    end
    
    assert_match(/Usage: rss add URL/, output[0])
    assert_equal [], @feed_repo.all
  end
end
