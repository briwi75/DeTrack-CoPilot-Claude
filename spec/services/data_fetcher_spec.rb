require 'spec_helper'
require 'webmock/rspec'

RSpec.describe ClientAnalyzer::Services::DataFetcher do
  let(:valid_json_data) do
    [
      {
        "id" => 1,
        "full_name" => "John Doe",
        "email" => "john.doe@example.com"
      },
      {
        "id" => 2,
        "full_name" => "Jane Smith", 
        "email" => "jane.smith@example.com"
      }
    ].to_json
  end
  
  let(:test_url) { 'https://example.com/clients.json' }
  let(:data_fetcher) { described_class.new(url: test_url) }

  before do
    WebMock.disable_net_connect!
  end

  after do
    WebMock.reset!
  end

  describe '#initialize' do
    it 'uses default URL when none provided' do
      fetcher = described_class.new
      expect(fetcher.url).to eq(described_class::DEFAULT_URL)
    end

    it 'uses provided URL' do
      fetcher = described_class.new(url: test_url)
      expect(fetcher.url).to eq(test_url)
    end
  end

  describe '#fetch_clients' do
    context 'with successful HTTP response' do
      before do
        stub_request(:get, test_url)
          .to_return(
            status: 200,
            body: valid_json_data,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'fetches and parses clients successfully' do
        clients = data_fetcher.fetch_clients
        
        expect(clients).to be_an(Array)
        expect(clients.length).to eq(2)
        
        expect(clients.first).to be_a(ClientAnalyzer::Client)
        expect(clients.first.full_name).to eq('John Doe')
        expect(clients.first.email).to eq('john.doe@example.com')
      end
    end

    context 'with HTTP errors' do
      it 'raises DataFetchError for 404' do
        stub_request(:get, test_url).to_return(status: 404)
        
        expect { data_fetcher.fetch_clients }.to raise_error(
          ClientAnalyzer::Services::DataFetcher::DataFetchError,
          /Failed to fetch data.*HTTP 404/
        )
      end

      it 'raises DataFetchError for network timeout' do
        stub_request(:get, test_url).to_timeout
        
        expect { data_fetcher.fetch_clients }.to raise_error(
          ClientAnalyzer::Services::DataFetcher::DataFetchError,
          /Failed to fetch data.*expired/i
        )
      end

      it 'raises DataFetchError for socket error' do
        stub_request(:get, test_url).to_raise(SocketError.new('Connection failed'))
        
        expect { data_fetcher.fetch_clients }.to raise_error(
          ClientAnalyzer::Services::DataFetcher::DataFetchError,
          /Failed to fetch data.*Connection failed/
        )
      end
    end

    context 'with invalid JSON' do
      it 'raises InvalidDataError for malformed JSON' do
        stub_request(:get, test_url).to_return(
          status: 200,
          body: 'invalid json'
        )
        
        expect { data_fetcher.fetch_clients }.to raise_error(
          ClientAnalyzer::Services::DataFetcher::InvalidDataError,
          /Invalid JSON format/
        )
      end

      it 'raises InvalidDataError for non-array JSON' do
        stub_request(:get, test_url).to_return(
          status: 200,
          body: '{"message": "not an array"}'
        )
        
        expect { data_fetcher.fetch_clients }.to raise_error(
          ClientAnalyzer::Services::DataFetcher::InvalidDataError,
          /Expected array of clients, got Hash/
        )
      end

      it 'raises InvalidDataError for empty array' do
        stub_request(:get, test_url).to_return(
          status: 200,
          body: '[]'
        )
        
        expect { data_fetcher.fetch_clients }.to raise_error(
          ClientAnalyzer::Services::DataFetcher::InvalidDataError,
          /No valid clients found in dataset/
        )
      end
    end

    context 'with invalid client data' do
      it 'raises InvalidDataError for missing required fields' do
        invalid_data = [
          {
            "id" => 1,
            "full_name" => "John Doe"
            # missing email
          }
        ].to_json
        
        stub_request(:get, test_url).to_return(
          status: 200,
          body: invalid_data
        )
        
        expect { data_fetcher.fetch_clients }.to raise_error(
          ClientAnalyzer::Services::DataFetcher::InvalidDataError,
          /Client missing required fields: email/
        )
      end

      it 'raises InvalidDataError for null values' do
        invalid_data = [
          {
            "id" => 1,
            "full_name" => nil,
            "email" => "john@example.com"
          }
        ].to_json
        
        stub_request(:get, test_url).to_return(
          status: 200,
          body: invalid_data
        )
        
        expect { data_fetcher.fetch_clients }.to raise_error(
          ClientAnalyzer::Services::DataFetcher::InvalidDataError,
          /Client missing required fields: full_name/
        )
      end
    end
  end
end