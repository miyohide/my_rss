module RSSReader
  module Commands
    # 登録されているRSSフィードの一覧を表示するコマンドクラス
    class List
      # 初期化メソッド
      # @param feed_repo [FeedRepository] フィードリポジトリ
      def initialize(feed_repo)
        @feed_repo = feed_repo
      end

      # コマンドを実行する
      # 登録されている全てのフィードURLを番号付きで表示する
      def run
        puts "=== Registered RSS Feeds ==="
        @feed_repo.all.each_with_index do |f, i|
          puts "#{i+1}. #{f}"
        end
      end
    end
  end
end
