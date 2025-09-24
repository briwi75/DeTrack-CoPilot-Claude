require 'thor'

module ClientAnalyzer
  class CLI < Thor
    class_option :url, type: :string, desc: 'URL to fetch client data from'

    # Define custom error handling
    def self.exit_on_failure?
      true
    end

    # Override start method to catch argument errors
    def self.start(given_args = ARGV, config = {})
      # Check for search command with multiple arguments
      if given_args.length > 2 && given_args[0] == "search"
        search_args = given_args[1..-1]
        instance = new
        instance.send(:search_multiple_args_error, search_args)
        return
      end
      super
    rescue Thor::Error => e
      # Handle other Thor errors gracefully if needed
      raise e
    end

    desc "search QUERY", "Search for clients by name"
    long_desc <<-LONGDESC
      Search for clients whose names contain the given query string.
      The search is case-insensitive and matches partial names.

      Examples:
        $ client_analyzer search "John"
        $ client_analyzer search "Smith"
    LONGDESC
    def search(query)
      clients = fetch_clients
      search_service = Services::SearchService.new(clients)
      
      begin
        result = search_service.search_by_name(query)
        display_search_results(result)
      rescue Services::SearchService::InvalidQueryError => e
        error("Invalid search query: #{e.message}")
      end
    rescue => e
      error("Search failed: #{e.message}")
    end

    desc "duplicates", "Find clients with duplicate email addresses"
    long_desc <<-LONGDESC
      Find all clients that share the same email address.
      Email comparison is case-insensitive.

      Example:
        $ client_analyzer duplicates
    LONGDESC
    def duplicates
      clients = fetch_clients
      duplicate_service = Services::DuplicateService.new(clients)
      
      result = duplicate_service.find_duplicate_emails
      display_duplicate_results(result)
    rescue => e
      error("Duplicate search failed: #{e.message}")
    end

    desc "version", "Show version information"
    def version
      puts "Client Analyzer #{ClientAnalyzer::VERSION}"
    end

    private

    def fetch_clients
      data_fetcher_options = {}
      data_fetcher_options[:url] = options[:url] if options[:url]
      data_fetcher = Services::DataFetcher.new(**data_fetcher_options)
      
      say("Fetching client data...", :blue)
      clients = data_fetcher.fetch_clients
      say("Successfully loaded #{clients.length} clients", :green)
      
      clients
    rescue Services::DataFetcher::DataFetchError => e
      error("Failed to fetch data: #{e.message}")
    rescue Services::DataFetcher::InvalidDataError => e
      error("Invalid data format: #{e.message}")
    end

    def display_search_results(result)
      if result.empty?
        say("\nNo clients found matching '#{result.query}'", :yellow)
        return
      end

      say("\nFound #{result.total_results} client(s) matching '#{result.query}':", :green)
      say("-" * 60)
      
      result.clients.each do |client|
        say("#{client}", :white)
      end
      
      say("\nTotal results: #{result.total_results}", :blue)
    end

    def display_duplicate_results(result)
      if !result.has_duplicates?
        say("\nNo duplicate email addresses found", :green)
        return
      end

      say("\nFound #{result.total_duplicate_emails} email address(es) with duplicates:", :yellow)
      say("Total clients involved: #{result.total_duplicate_clients}", :blue)
      say("-" * 60)

      result.duplicate_groups.each do |email, clients|
        say("\nEmail: #{email} (#{clients.length} clients)", :red)
        clients.each do |client|
          say("  - #{client}", :white)
        end
      end

      say("\nSummary:", :blue)
      say("  Duplicate email addresses: #{result.total_duplicate_emails}")
      say("  Total clients with duplicates: #{result.total_duplicate_clients}")
    end

    def error(message)
      say("Error: #{message}", :red)
      exit(1)
    end

    def search_multiple_args_error(args)
      say("Error: Search accepts only a single query.", :red)
      say("For multi-word searches, enclose the query in quotes.", :yellow)
      say("", :white)
      say("Examples:", :blue)
      say("  client_analyzer search Smith", :white)
      say("  client_analyzer search \"John Doe\"", :white)
      say("", :white)
      say("You provided: #{args.join(' ')}", :red)
      exit(1)
    end
  end
end