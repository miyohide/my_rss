#!/usr/bin/env ruby
require 'json'
require 'rss'
require 'open-uri'
require 'fileutils'

DATA_DIR = File.join(File.dirname(__dir__), "data")
FEED_FILE = File.join(DATA_DIR, "feeds.json")
READ_FILE = File.join(DATA_DIR, "read_items.json")

FileUtils.mkdir_p(DATA_DIR)

# 初期化
unless File.exist?(FEED_FILE)
  File.write(FEED_FILE, JSON.pretty_generate({ feeds: [] }))
end

unless File.exist?(READ_FILE)
  File.write(READ_FILE, JSON.pretty_generate({ read: [] }))
end

feeds = JSON.parse(File.read(FEED_FILE))
read_items = JSON.parse(File.read(READ_FILE))

command = ARGV.shift

def save_feeds(data)
  File.write(FEED_FILE, JSON.pretty_generate(data))
end

def save_read_items(data)
  File.write(READ_FILE, JSON.pretty_generate(data))
end

case command
when "add"
  url = ARGV.shift
  if url.nil?
    puts "Usage: rss add URL"
    exit 1
  end

  feeds["feeds"] << url
  feeds["feeds"].uniq!
  save_feeds(feeds)

  puts "Added: #{url}"

when "list"
  puts "=== Registered RSS Feeds ==="
  feeds["feeds"].each_with_index do |f, i|
    puts "#{i+1}. #{f}"
  end

when "fetch"
  target = ARGV.shift

  urls = if target
           [target]
         else
           feeds["feeds"]
         end

  urls.each do |url|
    puts "\n=== Fetching #{url} ==="

    begin
      content = URI.open(url).read
      rss = RSS::Parser.parse(content)

      rss.items.each do |item|
        id = item.link.to_s

        next if read_items["read"].include?(id)

        puts "- #{item.title}"
        puts "  #{item.link}"
        puts "  #{item.pubDate}"
        puts

        # 既読登録
        read_items["read"] << id
      end

    rescue => e
      puts "Error: #{e}"
    end
  end

  save_read_items(read_items)

else
  puts <<~USAGE
  Usage:
    rss add URL    # RSS URL を登録
    rss list       # フィード一覧
    rss fetch      # 全フィードの新着記事を取得
    rss fetch URL  # 特定URLの新着記事だけ取得
  USAGE
end
