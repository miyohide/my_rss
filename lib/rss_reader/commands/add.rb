module RSSReader
  module Commands
    # RSSフィードを追加するコマンドクラス
    class Add
      # 初期化メソッド
      # @param feed_repo [FeedRepository] フィードリポジトリ
      def initialize(feed_repo)
        @feed_repo = feed_repo
      end

      # コマンドを実行する
      # @param args [Array<String>] コマンドライン引数（URLを含む）
      def run(args)
        url = args.shift
        unless url
          puts "Usage: rss add URL"
          return
        end

        @feed_repo.add(url)
        puts "Added: #{url}"
      end
    end
  end
end
