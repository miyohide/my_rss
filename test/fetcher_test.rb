require_relative 'test_helper'
require_relative '../lib/rss_reader/fetcher'
require 'rss'

class FetcherTest < Minitest::Test
  def setup
    @fetcher = RSSReader::Fetcher.new
  end

  def test_fetch_returns_rss_object
    # モックRSSフィードを作成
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

    # URI.openをスタブ化
    mock_io = StringIO.new(rss_content)
    URI.stub :open, mock_io do
      result = @fetcher.fetch("https://example.com/feed.xml")
      
      assert_instance_of RSS::Rss, result
      assert_equal "Test Feed", result.channel.title
      assert_equal 1, result.items.length
      assert_equal "Test Article", result.items.first.title
    end
  end

  def test_fetch_raises_error_on_invalid_url
    # URI.openが例外を投げるようにスタブ化
    URI.stub :open, ->(_url) { raise StandardError, "Invalid URL" } do
      assert_raises(StandardError) do
        @fetcher.fetch("invalid_url")
      end
    end
  end
end
