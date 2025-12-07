require 'json'
require 'fileutils'

module RSSReader
  class ReadItemRepository
    FILE = File.join(__dir__, "../../data/read_items.json")

    def initialize
      FileUtils.mkdir_p(File.dirname(FILE))
      unless File.exist?(FILE)
        File.write(FILE, JSON.pretty_generate({ read: [] }))
      end
      @data = JSON.parse(File.read(FILE))
    end

    def read?(link)
      @data["read"].include?(link)
    end

    def mark_read(link)
      @data["read"] << link
      @data["read"].uniq!
      save
    end

    private

    def save
      File.write(FILE, JSON.pretty_generate(@data))
    end
  end
end
