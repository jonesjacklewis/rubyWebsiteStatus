# frozen_string_literal: true

require 'sinatra'
require 'yaml'
require_relative 'checker'
require_relative 'saver'

get '/' do
  sites = YAML.load_file('sites.yml')
  @results = sites.map { |site| Checker.check(site['name'], site['url']) }

  @results.each do |r|
    Saver.save(r.url, r.ms) if r.up
  end

  @urls = Saver.extract_all_urls

  url_times_map = {}

  @urls.each do |url|
    url_times_map[url] = Saver.extract_times_for_url(url)
  end
  @url_times_map = url_times_map
  erb :index
end
