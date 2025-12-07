module RSSReader
  module Commands
    class List
      def initialize(feed_repo)
        @feed_repo = feed_repo
      end

      def run
        puts "=== Registered RSS Feeds ==="
        @feed_repo.all.each_with_index do |f, i|
          puts "#{i+1}. #{f}"
        end
      end
    end
  end
end
