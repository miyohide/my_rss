require 'json'
require 'fileutils'

module RSSReader
  # RSSフィードのURLを管理するリポジトリクラス
  # feeds.jsonファイルへの読み書きを担当する
  class FeedRepository
    FILE = File.join(__dir__, "../../data/feeds.json")

    # 初期化メソッド
    # データディレクトリとファイルが存在しない場合は作成し、データを読み込む
    def initialize
      FileUtils.mkdir_p(File.dirname(FILE))
      unless File.exist?(FILE)
        File.write(FILE, JSON.pretty_generate({ feeds: [] }))
      end
      @data = JSON.parse(File.read(FILE))
    end

    # 登録されている全てのフィードURLを取得する
    # @return [Array<String>] フィードURLの配列
    def all
      @data["feeds"]
    end

    # 新しいフィードURLを追加する
    # @param url [String] 追加するフィードURL
    def add(url)
      @data["feeds"] << url
      @data["feeds"].uniq!
      save
    end

    private

    # データをファイルに保存する
    def save
      File.write(FILE, JSON.pretty_generate(@data))
    end
  end
end
