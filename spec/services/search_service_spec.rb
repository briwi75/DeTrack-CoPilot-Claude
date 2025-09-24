require 'spec_helper'

RSpec.describe ClientAnalyzer::Services::SearchService do
  let(:clients) do
    [
      ClientAnalyzer::Client.new(id: 1, full_name: 'John Doe', email: 'john@example.com'),
      ClientAnalyzer::Client.new(id: 2, full_name: 'Jane Smith', email: 'jane@example.com'),
      ClientAnalyzer::Client.new(id: 3, full_name: 'John Smith', email: 'johnsmith@example.com'),
      ClientAnalyzer::Client.new(id: 4, full_name: 'Alice Wilson', email: 'alice@example.com')
    ]
  end
  
  let(:search_service) { described_class.new(clients) }

  describe '#initialize' do
    it 'initializes with clients array' do
      expect(search_service.clients).to eq(clients)
    end
  end

  describe '#search_by_name' do
    context 'with valid queries' do
      it 'finds exact matches' do
        result = search_service.search_by_name('John Doe')
        
        expect(result.total_results).to eq(1)
        expect(result.clients.first.full_name).to eq('John Doe')
      end

      it 'finds partial matches' do
        result = search_service.search_by_name('John')
        
        expect(result.total_results).to eq(2)
        expect(result.clients.map(&:full_name)).to contain_exactly('John Doe', 'John Smith')
      end

      it 'is case insensitive' do
        result = search_service.search_by_name('john')
        
        expect(result.total_results).to eq(2)
        expect(result.clients.map(&:full_name)).to contain_exactly('John Doe', 'John Smith')
      end

      it 'handles queries with whitespace' do
        result = search_service.search_by_name('  Smith  ')
        
        expect(result.total_results).to eq(2)
        expect(result.clients.map(&:full_name)).to contain_exactly('Jane Smith', 'John Smith')
      end

      it 'returns empty result for no matches' do
        result = search_service.search_by_name('NonExistent')
        
        expect(result.total_results).to eq(0)
        expect(result.clients).to be_empty
        expect(result).to be_empty
      end

      context 'multi-word search behavior' do
        it 'searches for exact full name match with multi-word query' do
          result = search_service.search_by_name('John Doe')
          
          expect(result.total_results).to eq(1)
          expect(result.clients.first.full_name).to eq('John Doe')
          expect(result.clients.map(&:full_name)).not_to include('John Smith')
        end

        it 'searches for exact full name match case-insensitively' do
          result = search_service.search_by_name('jane smith')
          
          expect(result.total_results).to eq(1)
          expect(result.clients.first.full_name).to eq('Jane Smith')
        end

        it 'finds no matches for partial multi-word query that does not match any full name' do
          result = search_service.search_by_name('John Wilson')
          
          expect(result.total_results).to eq(0)
          expect(result.clients).to be_empty
        end

        it 'finds matches when multi-word query is contained within a name' do
          # Add a client with a longer name to test partial matching
          extended_clients = clients + [
            ClientAnalyzer::Client.new(id: 5, full_name: 'John Doe Smith', email: 'jds@example.com')
          ]
          extended_service = described_class.new(extended_clients)
          
          result = extended_service.search_by_name('John Doe')
          
          expect(result.total_results).to eq(2)
          expect(result.clients.map(&:full_name)).to contain_exactly('John Doe', 'John Doe Smith')
        end
      end
    end

    context 'with invalid queries' do
      it 'raises error for nil query' do
        expect { search_service.search_by_name(nil) }.to raise_error(
          ClientAnalyzer::Services::SearchService::InvalidQueryError,
          'Query cannot be nil'
        )
      end

      it 'raises error for empty query' do
        expect { search_service.search_by_name('') }.to raise_error(
          ClientAnalyzer::Services::SearchService::InvalidQueryError,
          'Query cannot be empty'
        )
      end

      it 'raises error for whitespace-only query' do
        expect { search_service.search_by_name('   ') }.to raise_error(
          ClientAnalyzer::Services::SearchService::InvalidQueryError,
          'Query cannot be empty'
        )
      end

      it 'raises error for single character query' do
        expect { search_service.search_by_name('J') }.to raise_error(
          ClientAnalyzer::Services::SearchService::InvalidQueryError,
          'Query must be at least 2 characters long'
        )
      end
    end
  end
end

RSpec.describe ClientAnalyzer::Services::SearchResult do
  let(:clients) do
    [
      ClientAnalyzer::Client.new(id: 1, full_name: 'John Doe', email: 'john@example.com'),
      ClientAnalyzer::Client.new(id: 2, full_name: 'John Smith', email: 'johnsmith@example.com')
    ]
  end
  
  let(:search_result) { described_class.new(query: 'John', total_results: 2, clients: clients) }

  describe '#initialize' do
    it 'initializes with provided attributes' do
      expect(search_result.query).to eq('John')
      expect(search_result.total_results).to eq(2)
      expect(search_result.clients).to eq(clients)
    end
  end

  describe '#empty?' do
    it 'returns false when there are results' do
      expect(search_result.empty?).to be false
    end

    it 'returns true when there are no results' do
      empty_result = described_class.new(query: 'Nobody', total_results: 0, clients: [])
      expect(empty_result.empty?).to be true
    end
  end

  describe '#to_h' do
    it 'returns hash representation' do
      expected_hash = {
        query: 'John',
        total_results: 2,
        clients: [
          { id: 1, full_name: 'John Doe', email: 'john@example.com' },
          { id: 2, full_name: 'John Smith', email: 'johnsmith@example.com' }
        ]
      }
      
      expect(search_result.to_h).to eq(expected_hash)
    end
  end
end