require 'rspec/core/rake_task'

# Default task
task default: [:spec]

# RSpec task
RSpec::Core::RakeTask.new(:spec) do |t|
  t.pattern = 'spec/**/*_spec.rb'
  t.rspec_opts = '--format documentation'
end

desc "Run all tests"
task test: :spec

desc "Run tests with coverage report"
task :coverage do
  ENV['COVERAGE'] = 'true'
  Rake::Task[:spec].invoke
  puts "\nCoverage report generated in coverage/index.html"
end

desc "Install dependencies"
task :install do
  system("bundle install")
end

desc "Run the application with sample search"
task :demo do
  puts "Running demo search..."
  system("bundle exec ./client_analyzer search John")
  puts "\nRunning demo duplicates..."
  system("bundle exec ./client_analyzer duplicates")
end

desc "Show application version"
task :version do
  system("bundle exec ./client_analyzer version")
end

desc "Run Ruby lint (if rubocop is available)"
task :lint do
  if system("which rubocop > /dev/null 2>&1")
    system("rubocop")
  else
    puts "Rubocop not available. Install with: gem install rubocop"
  end
end

desc "Clean up generated files"
task :clean do
  FileUtils.rm_rf('coverage')
  puts "Cleaned coverage directory"
end

task default: :spec