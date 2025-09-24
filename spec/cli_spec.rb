require 'spec_helper'

RSpec.describe ClientAnalyzer::CLI do
  let(:mock_clients) do
    [
      ClientAnalyzer::Client.new(id: 1, full_name: 'John Doe', email: 'john@example.com'),
      ClientAnalyzer::Client.new(id: 2, full_name: 'Jane Smith', email: 'jane@example.com'),
      ClientAnalyzer::Client.new(id: 3, full_name: 'John Smith', email: 'john@example.com')
    ]
  end

  let(:mock_data_fetcher) { instance_double(ClientAnalyzer::Services::DataFetcher) }

  before do
    allow(ClientAnalyzer::Services::DataFetcher).to receive(:new).and_return(mock_data_fetcher)
    allow(mock_data_fetcher).to receive(:fetch_clients).and_return(mock_clients)
  end

  describe '#search' do
    context 'with successful search' do
      it 'displays search results' do
        output = capture_output { described_class.start(['search', 'John']) }
        
        expect(output).to include('Fetching client data...')
        expect(output).to include('Successfully loaded 3 clients')
        expect(output).to include("Found 2 client(s) matching 'John'")
        expect(output).to include('John Doe')
        expect(output).to include('John Smith')
        expect(output).to include('Total results: 2')
      end

      it 'displays no results message when no matches found' do
        output = capture_output { described_class.start(['search', 'NonExistent']) }
        
        expect(output).to include("No clients found matching 'NonExistent'")
      end

      it 'searches for exact match with quoted multi-word query' do
        output = capture_output { described_class.start(['search', 'John Doe']) }
        
        expect(output).to include('Fetching client data...')
        expect(output).to include('Successfully loaded 3 clients')
        expect(output).to include("Found 1 client(s) matching 'John Doe'")
        expect(output).to include('John Doe')
        expect(output).not_to include('John Smith')
        expect(output).to include('Total results: 1')
      end
    end

    context 'with multi-word arguments' do
      it 'shows user-friendly error message when multiple unquoted arguments provided' do
        output = capture_output_and_errors do 
          expect { described_class.start(['search', 'John', 'Doe']) }.to raise_error(SystemExit)
        end
        
        expect(output).to include('Error: Search accepts only a single query')
        expect(output).to include('For multi-word searches, enclose the query in quotes')
        expect(output).to include('client_analyzer search "John Doe"')
        expect(output).to include('You provided: John Doe')
      end
    end

    context 'with invalid search query' do
      it 'shows error for invalid query' do
        expect { described_class.start(['search', 'J']) }.to raise_error(SystemExit)
      end
    end

    context 'with data fetching errors' do
      before do
        allow(mock_data_fetcher).to receive(:fetch_clients)
          .and_raise(ClientAnalyzer::Services::DataFetcher::DataFetchError, 'Network error')
      end

      it 'shows error message and exits' do
        expect { described_class.start(['search', 'John']) }.to raise_error(SystemExit)
      end
    end
  end

  describe '#duplicates' do
    context 'with duplicates found' do
      it 'displays duplicate results' do
        output = capture_output { described_class.start(['duplicates']) }
        
        expect(output).to include('Fetching client data...')
        expect(output).to include('Successfully loaded 3 clients')
        expect(output).to include('Found 1 email address(es) with duplicates')
        expect(output).to include('Total clients involved: 2')
        expect(output).to include('john@example.com (2 clients)')
        expect(output).to include('John Doe')
        expect(output).to include('John Smith')
      end
    end

    context 'with no duplicates' do
      let(:unique_clients) do
        [
          ClientAnalyzer::Client.new(id: 1, full_name: 'John Doe', email: 'john@example.com'),
          ClientAnalyzer::Client.new(id: 2, full_name: 'Jane Smith', email: 'jane@example.com')
        ]
      end

      before do
        allow(mock_data_fetcher).to receive(:fetch_clients).and_return(unique_clients)
      end

      it 'displays no duplicates message' do
        output = capture_output { described_class.start(['duplicates']) }
        
        expect(output).to include('No duplicate email addresses found')
      end
    end
  end

  describe '#version' do
    it 'displays version information' do
      output = capture_output { described_class.start(['version']) }
      
      expect(output).to include("Client Analyzer #{ClientAnalyzer::VERSION}")
    end
  end

  private

  def capture_output
    original_stdout = $stdout
    $stdout = StringIO.new
    yield
    $stdout.string
  ensure
    $stdout = original_stdout
  end

  def capture_output_and_errors
    original_stdout = $stdout
    original_stderr = $stderr
    $stdout = $stderr = StringIO.new
    
    yield
    
    $stdout.string
  ensure
    $stdout = original_stdout
    $stderr = original_stderr
  end
end