require 'rss'
require 'open-uri'

module RSSReader
  class Fetcher
    def fetch(url)
      content = URI.open(url).read
      RSS::Parser.parse(content)
    end
  end
end
