require 'json'
require 'fileutils'

module RSSReader
  # 既読記事を管理するリポジトリクラス
  # read_items.jsonファイルへの読み書きを担当する
  class ReadItemRepository
    FILE = File.join(__dir__, "../../data/read_items.json")

    # 初期化メソッド
    # データディレクトリとファイルが存在しない場合は作成し、データを読み込む
    def initialize
      FileUtils.mkdir_p(File.dirname(FILE))
      unless File.exist?(FILE)
        File.write(FILE, JSON.pretty_generate({ read: [] }))
      end
      @data = JSON.parse(File.read(FILE))
    end

    # 指定されたリンクが既読かどうかを判定する
    # @param link [String] 記事のリンクURL
    # @return [Boolean] 既読の場合true、未読の場合false
    def read?(link)
      @data["read"].include?(link)
    end

    # 指定されたリンクを既読としてマークする
    # @param link [String] 記事のリンクURL
    def mark_read(link)
      @data["read"] << link
      @data["read"].uniq!
      save
    end

    private

    # データをファイルに保存する
    def save
      File.write(FILE, JSON.pretty_generate(@data))
    end
  end
end
