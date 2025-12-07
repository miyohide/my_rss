require_relative 'feed_repository'
require_relative 'read_item_repository'
require_relative 'fetcher'
require_relative 'commands/add'
require_relative 'commands/list'
require_relative 'commands/fetch'

module RSSReader
  class RSSReader
    def initialize
      @feed_repo = FeedRepository.new
      @read_repo = ReadItemRepository.new
      @fetcher   = Fetcher.new
    end

    def run(args)
      command = args.shift

      case command
      when "add"
        Commands::Add.new(@feed_repo).run(args)
      when "list"
        Commands::List.new(@feed_repo).run
      when "fetch"
        Commands::Fetch.new(@feed_repo, @read_repo, @fetcher).run(args)
      else
        puts <<~EOF
        Usage:
          rss add URL
          rss list
          rss fetch
          rss fetch URL
        EOF
      end
    end
  end
end
