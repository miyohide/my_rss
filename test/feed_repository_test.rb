require_relative 'test_helper'
require_relative '../lib/rss_reader/feed_repository'

class FeedRepositoryTest < Minitest::Test
  include TestHelper

  def setup
    super
    # テスト用のFILE定数を上書き
    @original_file = RSSReader::FeedRepository::FILE
    RSSReader::FeedRepository.send(:remove_const, :FILE)
    RSSReader::FeedRepository.const_set(:FILE, File.join(TEST_DATA_DIR, 'feeds.json'))
    @repo = RSSReader::FeedRepository.new
  end

  def teardown
    RSSReader::FeedRepository.send(:remove_const, :FILE)
    RSSReader::FeedRepository.const_set(:FILE, @original_file)
    super
  end

  def test_initialize_creates_file_if_not_exists
    assert File.exist?(RSSReader::FeedRepository::FILE)
    data = JSON.parse(File.read(RSSReader::FeedRepository::FILE))
    assert_equal({ "feeds" => [] }, data)
  end

  def test_all_returns_empty_array_initially
    assert_equal [], @repo.all
  end

  def test_add_adds_feed_url
    @repo.add("https://example.com/feed.xml")
    assert_equal ["https://example.com/feed.xml"], @repo.all
  end

  def test_add_removes_duplicates
    @repo.add("https://example.com/feed.xml")
    @repo.add("https://example.com/feed.xml")
    assert_equal ["https://example.com/feed.xml"], @repo.all
  end

  def test_add_persists_to_file
    @repo.add("https://example.com/feed.xml")
    
    # 新しいインスタンスを作成してファイルから読み込む
    new_repo = RSSReader::FeedRepository.new
    assert_equal ["https://example.com/feed.xml"], new_repo.all
  end
end
