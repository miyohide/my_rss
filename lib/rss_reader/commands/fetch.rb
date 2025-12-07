module RSSReader
  module Commands
    # RSSフィードから新着記事を取得して表示するコマンドクラス
    class Fetch
      # 初期化メソッド
      # @param feed_repo [FeedRepository] フィードリポジトリ
      # @param read_repo [ReadItemRepository] 既読記事リポジトリ
      # @param fetcher [Fetcher] RSSフェッチャー
      def initialize(feed_repo, read_repo, fetcher)
        @feed_repo = feed_repo
        @read_repo = read_repo
        @fetcher = fetcher
      end

      # コマンドを実行する
      # @param args [Array<String>] コマンドライン引数（特定のURLを指定可能）
      # 引数がない場合は登録されている全てのフィードを取得する
      def run(args)
        target = args.shift
        urls = target ? [target] : @feed_repo.all

        urls.each do |url|
          puts "\n=== Fetching #{url} ==="
          begin
            rss = @fetcher.fetch(url)
            rss.items.each do |item|
              id = item.link.to_s
              next if @read_repo.read?(id)

              puts "- #{item.title}"
              puts "  #{item.link}"
              puts "  #{item.pubDate}"
              puts

              @read_repo.mark_read(id)
            end
          rescue => e
            puts "Error: #{e}"
          end
        end
      end
    end
  end
end
