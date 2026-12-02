# frozen_string_literal: true

require 'sinatra'
require 'yaml'
require_relative 'checker'

get '/' do
  sites = YAML.load_file('sites.yml')
  @results = sites.map { |site| Checker.check(site['name'], site['url']) }
  erb :index
end
