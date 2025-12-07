module RSSReader
  module Commands
    class Add
      def initialize(feed_repo)
        @feed_repo = feed_repo
      end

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
