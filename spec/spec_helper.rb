require 'simplecov'

# Configure SimpleCov
SimpleCov.start do
  add_filter '/spec/'
  add_filter '/vendor/'
  
  add_group 'Models', 'lib/client_analyzer/models'
  add_group 'Services', 'lib/client_analyzer/services'
  add_group 'CLI', 'lib/client_analyzer/cli.rb'
  
  # Set minimum coverage threshold
  minimum_coverage 90
end

require_relative '../lib/client_analyzer'

RSpec.configure do |config|
  config.color = true
  config.formatter = :documentation
  config.order = :random
end