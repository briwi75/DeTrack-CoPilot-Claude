require 'net/http'
require 'json'

module ClientAnalyzer
  module Services
    class DataFetcher
      DEFAULT_URL = 'https://appassets02.shiftcare.com/manual/clients.json'

      class DataFetchError < StandardError; end
      class InvalidDataError < StandardError; end

      attr_reader :url

      def initialize(url: DEFAULT_URL)
        @url = url
      end

      def fetch_clients
        raw_data = fetch_data
        parse_clients(raw_data)
      rescue Net::HTTPError, SocketError, Timeout::Error => e
        raise DataFetchError, "Failed to fetch data from #{url}: #{e.message}"
      rescue JSON::ParserError => e
        raise InvalidDataError, "Invalid JSON format: #{e.message}"
      end

      private

      def fetch_data
        uri = URI(url)
        
        Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == 'https') do |http|
          request = Net::HTTP::Get.new(uri)
          response = http.request(request)
          
          unless response.is_a?(Net::HTTPSuccess)
            raise Net::HTTPError.new("HTTP #{response.code}: #{response.message}", response)
          end
          
          response.body
        end
      end

      def parse_clients(json_data)
        parsed_data = JSON.parse(json_data)
        
        unless parsed_data.is_a?(Array)
          raise InvalidDataError, "Expected array of clients, got #{parsed_data.class}"
        end

        clients = parsed_data.map do |client_data|
          validate_client_data(client_data)
          Client.from_hash(client_data)
        end

        if clients.empty?
          raise InvalidDataError, "No valid clients found in dataset"
        end

        clients
      end

      def validate_client_data(data)
        required_fields = %w[id full_name email]
        missing_fields = required_fields.reject { |field| data.key?(field) && !data[field].nil? }
        
        unless missing_fields.empty?
          raise InvalidDataError, "Client missing required fields: #{missing_fields.join(', ')}"
        end
      end
    end
  end
end