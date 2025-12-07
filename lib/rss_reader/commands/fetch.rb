module RSSReader
  module Commands
    class Fetch
      def initialize(feed_repo, read_repo, fetcher)
        @feed_repo = feed_repo
        @read_repo = read_repo
        @fetcher = fetcher
      end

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
