require 'json'
require 'fileutils'

module RSSReader
  class FeedRepository
    FILE = File.join(__dir__, "../../data/feeds.json")

    def initialize
      FileUtils.mkdir_p(File.dirname(FILE))
      unless File.exist?(FILE)
        File.write(FILE, JSON.pretty_generate({ feeds: [] }))
      end
      @data = JSON.parse(File.read(FILE))
    end

    def all
      @data["feeds"]
    end

    def add(url)
      @data["feeds"] << url
      @data["feeds"].uniq!
      save
    end

    private

    def save
      File.write(FILE, JSON.pretty_generate(@data))
    end
  end
end
