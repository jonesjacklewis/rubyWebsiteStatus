# frozen_string_literal: true

require 'net/http'
require 'openssl'
require 'benchmark'

Result = Data.define(:name, :url, :up, :status, :ms)

module Checker
  def self.check(name, url)
    uri = URI(url)
    response = nil
    seconds = Benchmark.realtime do
      request = Net::HTTP::Get.new(uri)
      request['User-Agent'] = 'status-page (https://jackljones.com)'
      request['Accept'] = 'text/html'
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https',
                                                     open_timeout: 5, read_timeout: 5) do |http|
        http.request(request)
      end
    end

    code = response.code.to_i
    up = code >= 200 && code <= 399
    Result.new(name, url, up, code, (seconds * 1000).round(2))
  rescue SocketError, Timeout::Error, SystemCallError, OpenSSL::SSL::SSLError
    Result.new(name, url, false, nil, nil)
  end
end
