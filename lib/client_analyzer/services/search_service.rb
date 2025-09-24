module ClientAnalyzer
  module Services
    class SearchService
      class InvalidQueryError < StandardError; end

      attr_reader :clients

      def initialize(clients)
        @clients = clients
      end

      def search_by_name(query)
        raise InvalidQueryError, "Query cannot be nil" if query.nil?
        
        normalized_query = query.strip
        
        if normalized_query.empty?
          raise InvalidQueryError, "Query cannot be empty"
        end

        if normalized_query.length < 2
          raise InvalidQueryError, "Query must be at least 2 characters long"
        end

        matching_clients = clients.select { |client| client.matches_name?(normalized_query) }
        
        SearchResult.new(
          query: normalized_query,
          total_results: matching_clients.length,
          clients: matching_clients
        )
      end
    end

    class SearchResult
      attr_reader :query, :total_results, :clients

      def initialize(query:, total_results:, clients:)
        @query = query
        @total_results = total_results
        @clients = clients
      end

      def empty?
        total_results.zero?
      end

      def to_h
        {
          query: query,
          total_results: total_results,
          clients: clients.map(&:to_h)
        }
      end
    end
  end
end