# encoding: utf-8
require 'net/http'
require 'json'
require 'uri'

BASE_URL    = ENV['SUPABASE_URL']
SERVICE_KEY = ENV['SUPABASE_SERVICE_KEY']

def request(method, path, body = nil)
  url  = URI("#{BASE_URL}/rest/v1/#{path}")
  http = Net::HTTP.new(url.host, url.port)
  http.use_ssl = true

  req = case method
        when :get  then Net::HTTP::Get.new(url)
        when :post then Net::HTTP::Post.new(url)
        end

  req['apikey']          = SERVICE_KEY
  req['Authorization']   = "Bearer #{SERVICE_KEY}"
  req['Accept']          = 'application/json'
  req['Content-Type']    = 'application/json'
  req['Accept-Encoding'] = 'identity'
  req['Prefer']          = 'return=representation'
  req.body = body.to_json if body

  res = http.request(req)
  JSON.parse(res.body) rescue res.body
end

def list_articles
  articles = request(:get, 'articles?select=id,title,tags&limit=10')
  puts "\n=== TeamMind 記事一覧 ==="
  puts "件数: #{articles.size} 件\n\n"
  articles.each_with_index do |a, i|
    puts "#{i+1}. #{a['title']}"
    puts "   タグ: #{a['tags']&.join(', ')}"
  end
end

def search_by_tag(tag)
  articles = request(:get, "articles?select=id,title,tags&tags=cs.{#{tag}}")
  puts "\n=== タグ「#{tag}」の記事 ==="
  if articles.empty?
    puts "見つかりませんでした"
  else
    articles.each_with_index do |a, i|
      puts "#{i+1}. #{a['title']}"
    end
  end
end

def add_article
  puts "\n--- 記事を追加 ---"
  print "タイトル: "
  title = gets.chomp

  print "本文: "
  body = gets.chomp

  print "タグ（カンマ区切り）: "
  tags = gets.chomp.split(',').map(&:strip)

  result = request(:post, 'articles', {
    title: title,
    body:  body,
    tags:  tags
  })

  if result.is_a?(Array) && result.first&.dig('id')
    puts "✅ 記事を追加しました: #{result.first['title']}"
  else
    puts "❌ 追加失敗: #{result}"
  end
end

loop do
  puts "\n[1] 記事一覧  [2] タグで検索  [3] 記事を追加  [4] 終了"
  print "選択: "
  choice = gets.chomp

  case choice
  when "1" then list_articles
  when "2"
    print "タグ名: "
    tag = gets.chomp
    search_by_tag(tag)
  when "3" then add_article
  when "4"
    puts "終了します"
    break
  else
    puts "1〜4 を入力してください"
  end
end
