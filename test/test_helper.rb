require 'minitest/autorun'
require 'fileutils'
require 'json'

# テスト用の一時ディレクトリを使用
TEST_DATA_DIR = File.join(__dir__, 'tmp')

# テスト前後でデータディレクトリをクリーンアップ
module TestHelper
  def setup
    FileUtils.rm_rf(TEST_DATA_DIR)
    FileUtils.mkdir_p(TEST_DATA_DIR)
  end

  def teardown
    FileUtils.rm_rf(TEST_DATA_DIR)
  end
end
