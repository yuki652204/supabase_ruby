# encoding: utf-8
require 'net/http'
require 'json'
require 'uri'

url = URI("#{ENV['SUPABASE_URL']}/rest/v1/articles?select=id,title,tags&limit=10")
http = Net::HTTP.new(url.host, url.port)
http.use_ssl = true

req = Net::HTTP::Get.new(url)
req['apikey']          = ENV['SUPABASE_SERVICE_KEY']
req['Authorization']   = "Bearer #{ENV['SUPABASE_SERVICE_KEY']}"
req['Accept']          = 'application/json'
req['Accept-Encoding'] = 'identity'

res = http.request(req)
articles = JSON.parse(res.body)

puts "=== TeamMind 記事一覧 ==="
puts "件数: #{articles.size} 件"
puts ""

articles.each_with_index do |a, i|
  puts "#{i+1}. #{a['title']}"
  puts "   タグ: #{a['tags'].join(', ')}"
end
