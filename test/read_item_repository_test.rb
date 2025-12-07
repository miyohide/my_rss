require_relative 'test_helper'
require_relative '../lib/rss_reader/read_item_repository'

class ReadItemRepositoryTest < Minitest::Test
  include TestHelper

  def setup
    super
    # テスト用のFILE定数を上書き
    @original_file = RSSReader::ReadItemRepository::FILE
    RSSReader::ReadItemRepository.send(:remove_const, :FILE)
    RSSReader::ReadItemRepository.const_set(:FILE, File.join(TEST_DATA_DIR, 'read_items.json'))
    @repo = RSSReader::ReadItemRepository.new
  end

  def teardown
    RSSReader::ReadItemRepository.send(:remove_const, :FILE)
    RSSReader::ReadItemRepository.const_set(:FILE, @original_file)
    super
  end

  def test_initialize_creates_file_if_not_exists
    assert File.exist?(RSSReader::ReadItemRepository::FILE)
    data = JSON.parse(File.read(RSSReader::ReadItemRepository::FILE))
    assert_equal({ "read" => [] }, data)
  end

  def test_read_returns_false_for_unread_item
    refute @repo.read?("https://example.com/article1")
  end

  def test_mark_read_marks_item_as_read
    link = "https://example.com/article1"
    @repo.mark_read(link)
    assert @repo.read?(link)
  end

  def test_mark_read_removes_duplicates
    link = "https://example.com/article1"
    @repo.mark_read(link)
    @repo.mark_read(link)
    
    data = JSON.parse(File.read(RSSReader::ReadItemRepository::FILE))
    assert_equal 1, data["read"].count(link)
  end

  def test_mark_read_persists_to_file
    link = "https://example.com/article1"
    @repo.mark_read(link)
    
    # 新しいインスタンスを作成してファイルから読み込む
    new_repo = RSSReader::ReadItemRepository.new
    assert new_repo.read?(link)
  end
end
