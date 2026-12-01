# List Tracked Watches – Ruby example (stdlib only)
# Usage: WATCHLOG_API_KEY=your-key ruby list_products.rb
require "json"
require "net/http"
require "uri"

def call(method, url, body = nil)
  uri = URI(url)
  klass = { "GET" => Net::HTTP::Get, "POST" => Net::HTTP::Post, "PUT" => Net::HTTP::Put, "PATCH" => Net::HTTP::Patch, "DELETE" => Net::HTTP::Delete }[method]
  req = klass.new(uri)
  req["Authorization"] = "Bearer #{ENV.fetch("WATCHLOG_API_KEY")}"
  if body
    req["Content-Type"] = "application/json"
    req.body = body
  end
  res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 120) { |http| http.request(req) }
  abort "HTTP #{res.code}: #{res.body}" unless res.is_a?(Net::HTTPSuccess)
  res.body
end

uri = URI("https://www.watchlog.dev/api/v1/products")
uri.query = URI.encode_www_form('filter' => 'drops', 'limit' => '20')
response = call("GET", uri.to_s)

puts JSON.pretty_generate(JSON.parse(response))
