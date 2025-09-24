require 'rspec/core/rake_task'

RSpec::Core::RakeTask.new(:spec)

desc "Run all tests"
task test: :spec

desc "Run the application with sample search"
task :demo do
  puts "Running demo search..."
  system("./client_analyzer search John")
  puts "\nRunning demo duplicates..."
  system("./client_analyzer duplicates")
end

desc "Show application version"
task :version do
  system("./client_analyzer version")
end

task default: :spec