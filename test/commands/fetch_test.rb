require_relative '../test_helper'
require_relative '../../lib/rss_reader/commands/fetch'
require_relative '../../lib/rss_reader/feed_repository'
require_relative '../../lib/rss_reader/read_item_repository'
require_relative '../../lib/rss_reader/fetcher'
require 'rss'

class FetchCommandTest < Minitest::Test
  include TestHelper

  def setup
    super
    @original_feed_file = RSSReader::FeedRepository::FILE
    @original_read_file = RSSReader::ReadItemRepository::FILE
    RSSReader::FeedRepository.send(:remove_const, :FILE)
    RSSReader::ReadItemRepository.send(:remove_const, :FILE)
    RSSReader::FeedRepository.const_set(:FILE, File.join(TEST_DATA_DIR, 'feeds.json'))
    RSSReader::ReadItemRepository.const_set(:FILE, File.join(TEST_DATA_DIR, 'read_items.json'))
    
    @feed_repo = RSSReader::FeedRepository.new
    @read_repo = RSSReader::ReadItemRepository.new
    @fetcher = RSSReader::Fetcher.new
    @command = RSSReader::Commands::Fetch.new(@feed_repo, @read_repo, @fetcher)
  end

  def teardown
    RSSReader::FeedRepository.send(:remove_const, :FILE)
    RSSReader::ReadItemRepository.send(:remove_const, :FILE)
    RSSReader::FeedRepository.const_set(:FILE, @original_feed_file)
    RSSReader::ReadItemRepository.const_set(:FILE, @original_read_file)
    super
  end

  def test_run_fetches_and_displays_new_items
    @feed_repo.add("https://example.com/feed.xml")
    
    # モックRSSを作成
    mock_rss = create_mock_rss
    
    @fetcher.stub :fetch, mock_rss do
      output = capture_io do
        @command.run([])
      end
      
      assert_match(/Fetching https:\/\/example\.com\/feed\.xml/, output[0])
      assert_match(/Test Article/, output[0])
      assert_match(/https:\/\/example\.com\/article1/, output[0])
    end
    
    # 既読としてマークされているか確認
    assert @read_repo.read?("https://example.com/article1")
  end

  def test_run_skips_already_read_items
    @feed_repo.add("https://example.com/feed.xml")
    @read_repo.mark_read("https://example.com/article1")
    
    mock_rss = create_mock_rss
    
    @fetcher.stub :fetch, mock_rss do
      output = capture_io do
        @command.run([])
      end
      
      # 既読の記事は表示されない
      refute_match(/Test Article/, output[0])
    end
  end

  def test_run_with_specific_url
    @feed_repo.add("https://example.com/feed1.xml")
    @feed_repo.add("https://example.com/feed2.xml")
    
    mock_rss = create_mock_rss
    
    @fetcher.stub :fetch, mock_rss do
      output = capture_io do
        @command.run(["https://example.com/feed2.xml"])
      end
      
      # 指定したURLのみ取得
      assert_match(/Fetching https:\/\/example\.com\/feed2\.xml/, output[0])
      refute_match(/feed1\.xml/, output[0])
    end
  end

  def test_run_handles_fetch_errors
    @feed_repo.add("https://example.com/feed.xml")
    
    @fetcher.stub :fetch, ->(_url) { raise StandardError, "Network error" } do
      output = capture_io do
        @command.run([])
      end
      
      assert_match(/Error: Network error/, output[0])
    end
  end

  private

  def create_mock_rss
    rss_content = <<~RSS
      <?xml version="1.0" encoding="UTF-8"?>
      <rss version="2.0">
        <channel>
          <title>Test Feed</title>
          <link>https://example.com</link>
          <description>Test Description</description>
          <item>
            <title>Test Article</title>
            <link>https://example.com/article1</link>
            <pubDate>Mon, 01 Jan 2024 00:00:00 +0000</pubDate>
          </item>
        </channel>
      </rss>
    RSS
    RSS::Parser.parse(rss_content)
  end
end
