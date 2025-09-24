require 'spec_helper'

RSpec.describe ClientAnalyzer::Services::DuplicateService do
  let(:clients) do
    [
      ClientAnalyzer::Client.new(id: 1, full_name: 'John Doe', email: 'john@example.com'),
      ClientAnalyzer::Client.new(id: 2, full_name: 'Jane Smith', email: 'jane@example.com'),
      ClientAnalyzer::Client.new(id: 3, full_name: 'John Smith', email: 'john@example.com'), # duplicate email
      ClientAnalyzer::Client.new(id: 4, full_name: 'Alice Johnson', email: 'alice@example.com'),
      ClientAnalyzer::Client.new(id: 5, full_name: 'Bob Wilson', email: 'JANE@EXAMPLE.COM'), # case different duplicate
      ClientAnalyzer::Client.new(id: 6, full_name: 'Charlie Brown', email: 'charlie@example.com')
    ]
  end
  
  let(:duplicate_service) { described_class.new(clients) }

  describe '#initialize' do
    it 'initializes with clients array' do
      expect(duplicate_service.clients).to eq(clients)
    end
  end

  describe '#find_duplicate_emails' do
    it 'finds all duplicate email groups' do
      result = duplicate_service.find_duplicate_emails
      
      expect(result.total_duplicate_emails).to eq(2)
      expect(result.total_duplicate_clients).to eq(4)
      expect(result.has_duplicates?).to be true
    end

    it 'groups duplicates correctly' do
      result = duplicate_service.find_duplicate_emails
      
      john_group = result.duplicate_groups['john@example.com']
      expect(john_group.length).to eq(2)
      expect(john_group.map(&:full_name)).to contain_exactly('John Doe', 'John Smith')
      
      jane_group = result.duplicate_groups['jane@example.com']
      expect(jane_group.length).to eq(2)
      expect(jane_group.map(&:full_name)).to contain_exactly('Jane Smith', 'Bob Wilson')
    end

    it 'is case insensitive for email comparison' do
      result = duplicate_service.find_duplicate_emails
      
      # Should group 'jane@example.com' and 'JANE@EXAMPLE.COM' together
      jane_group = result.duplicate_groups['jane@example.com']
      expect(jane_group.length).to eq(2)
    end

    context 'with no duplicates' do
      let(:unique_clients) do
        [
          ClientAnalyzer::Client.new(id: 1, full_name: 'John Doe', email: 'john@example.com'),
          ClientAnalyzer::Client.new(id: 2, full_name: 'Jane Smith', email: 'jane@example.com'),
          ClientAnalyzer::Client.new(id: 3, full_name: 'Alice Johnson', email: 'alice@example.com')
        ]
      end
      
      let(:service_no_duplicates) { described_class.new(unique_clients) }

      it 'returns empty result when no duplicates exist' do
        result = service_no_duplicates.find_duplicate_emails
        
        expect(result.total_duplicate_emails).to eq(0)
        expect(result.total_duplicate_clients).to eq(0)
        expect(result.has_duplicates?).to be false
        expect(result.duplicate_groups).to be_empty
      end
    end

    context 'with edge cases' do
      let(:edge_case_clients) do
        [
          ClientAnalyzer::Client.new(id: 1, full_name: 'John', email: nil),
          ClientAnalyzer::Client.new(id: 2, full_name: 'Jane', email: ''),
          ClientAnalyzer::Client.new(id: 3, full_name: 'Alice', email: '  test@example.com  '),
          ClientAnalyzer::Client.new(id: 4, full_name: 'Bob', email: 'TEST@EXAMPLE.COM')
        ]
      end
      
      let(:edge_case_service) { described_class.new(edge_case_clients) }

      it 'handles nil and empty emails' do
        result = edge_case_service.find_duplicate_emails
        
        # Should find 2 duplicate groups: empty emails and test@example.com
        expect(result.total_duplicate_emails).to eq(2)
        
        # Empty email group (nil and empty string both normalize to '')
        empty_group = result.duplicate_groups['']
        expect(empty_group.length).to eq(2)
        expect(empty_group.map(&:full_name)).to contain_exactly('John', 'Jane')
        
        # test@example.com group
        test_group = result.duplicate_groups['test@example.com']
        expect(test_group.length).to eq(2)
        expect(test_group.map(&:full_name)).to contain_exactly('Alice', 'Bob')
      end
    end

    context 'with multiple duplicates for same email' do
      let(:multiple_duplicates) do
        [
          ClientAnalyzer::Client.new(id: 1, full_name: 'John 1', email: 'shared@example.com'),
          ClientAnalyzer::Client.new(id: 2, full_name: 'John 2', email: 'shared@example.com'),
          ClientAnalyzer::Client.new(id: 3, full_name: 'John 3', email: 'shared@example.com'),
          ClientAnalyzer::Client.new(id: 4, full_name: 'Unique', email: 'unique@example.com')
        ]
      end
      
      let(:multiple_service) { described_class.new(multiple_duplicates) }

      it 'handles more than 2 clients with same email' do
        result = multiple_service.find_duplicate_emails
        
        expect(result.total_duplicate_emails).to eq(1)
        expect(result.total_duplicate_clients).to eq(3)
        
        shared_group = result.duplicate_groups['shared@example.com']
        expect(shared_group.length).to eq(3)
        expect(shared_group.map(&:full_name)).to contain_exactly('John 1', 'John 2', 'John 3')
      end
    end
  end
end

RSpec.describe ClientAnalyzer::Services::DuplicateResult do
  let(:duplicate_groups) do
    {
      'john@example.com' => [
        ClientAnalyzer::Client.new(id: 1, full_name: 'John Doe', email: 'john@example.com'),
        ClientAnalyzer::Client.new(id: 3, full_name: 'John Smith', email: 'john@example.com')
      ],
      'jane@example.com' => [
        ClientAnalyzer::Client.new(id: 2, full_name: 'Jane Smith', email: 'jane@example.com'),
        ClientAnalyzer::Client.new(id: 5, full_name: 'Bob Wilson', email: 'jane@example.com')
      ]
    }
  end
  
  let(:duplicate_result) do
    described_class.new(
      total_duplicate_emails: 2,
      total_duplicate_clients: 4,
      duplicate_groups: duplicate_groups
    )
  end

  describe '#initialize' do
    it 'initializes with provided attributes' do
      expect(duplicate_result.total_duplicate_emails).to eq(2)
      expect(duplicate_result.total_duplicate_clients).to eq(4)
      expect(duplicate_result.duplicate_groups).to eq(duplicate_groups)
    end
  end

  describe '#has_duplicates?' do
    it 'returns true when there are duplicates' do
      expect(duplicate_result.has_duplicates?).to be true
    end

    it 'returns false when there are no duplicates' do
      no_duplicates = described_class.new(
        total_duplicate_emails: 0,
        total_duplicate_clients: 0,
        duplicate_groups: {}
      )
      expect(no_duplicates.has_duplicates?).to be false
    end
  end

  describe '#to_h' do
    it 'returns hash representation with client hashes' do
      hash_result = duplicate_result.to_h
      
      expect(hash_result[:total_duplicate_emails]).to eq(2)
      expect(hash_result[:total_duplicate_clients]).to eq(4)
      
      john_group = hash_result[:duplicate_groups]['john@example.com']
      expect(john_group).to be_an(Array)
      expect(john_group.first).to include(id: 1, full_name: 'John Doe', email: 'john@example.com')
    end
  end
end