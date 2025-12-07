require 'rss'
require 'open-uri'

module RSSReader
  # RSSフィードを取得してパースするクラス
  class Fetcher
    # 指定されたURLからRSSフィードを取得してパースする
    # @param url [String] RSSフィードのURL
    # @return [RSS::Rss] パースされたRSSオブジェクト
    # @raise [StandardError] フィードの取得やパースに失敗した場合
    def fetch(url)
      content = URI.open(url).read
      RSS::Parser.parse(content)
    end
  end
end
