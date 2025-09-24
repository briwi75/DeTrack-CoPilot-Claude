require 'spec_helper'

RSpec.describe ClientAnalyzer::Client do
  let(:client_data) do
    {
      'id' => 1,
      'full_name' => 'John Doe',
      'email' => 'john.doe@example.com'
    }
  end

  describe '#initialize' do
    it 'creates a client with required attributes' do
      client = described_class.new(id: 1, full_name: 'John Doe', email: 'john.doe@example.com')
      
      expect(client.id).to eq(1)
      expect(client.full_name).to eq('John Doe')
      expect(client.email).to eq('john.doe@example.com')
    end
  end

  describe '.from_hash' do
    it 'creates a client from hash with string keys' do
      client = described_class.from_hash(client_data)
      
      expect(client.id).to eq(1)
      expect(client.full_name).to eq('John Doe')
      expect(client.email).to eq('john.doe@example.com')
    end

    it 'creates a client from hash with symbol keys' do
      symbol_data = {
        id: 1,
        full_name: 'John Doe',
        email: 'john.doe@example.com'
      }
      
      client = described_class.from_hash(symbol_data)
      
      expect(client.id).to eq(1)
      expect(client.full_name).to eq('John Doe')
      expect(client.email).to eq('john.doe@example.com')
    end
  end

  describe '#==' do
    let(:client1) { described_class.new(id: 1, full_name: 'John Doe', email: 'john@example.com') }
    let(:client2) { described_class.new(id: 1, full_name: 'John Doe', email: 'john@example.com') }
    let(:client3) { described_class.new(id: 2, full_name: 'Jane Smith', email: 'jane@example.com') }

    it 'returns true for clients with same attributes' do
      expect(client1).to eq(client2)
    end

    it 'returns false for clients with different attributes' do
      expect(client1).not_to eq(client3)
    end

    it 'returns false when comparing with non-client object' do
      expect(client1).not_to eq("not a client")
    end
  end

  describe '#matches_name?' do
    let(:client) { described_class.new(id: 1, full_name: 'John Doe', email: 'john@example.com') }

    it 'returns true for exact match' do
      expect(client.matches_name?('John Doe')).to be true
    end

    it 'returns true for partial match' do
      expect(client.matches_name?('John')).to be true
      expect(client.matches_name?('Doe')).to be true
    end

    it 'is case insensitive' do
      expect(client.matches_name?('john')).to be true
      expect(client.matches_name?('JOHN DOE')).to be true
    end

    it 'handles whitespace in query' do
      expect(client.matches_name?('  John  ')).to be true
    end

    it 'returns false for non-matching query' do
      expect(client.matches_name?('Smith')).to be false
    end

    it 'returns false for nil query' do
      expect(client.matches_name?(nil)).to be false
    end

    it 'returns false for empty query' do
      expect(client.matches_name?('')).to be false
      expect(client.matches_name?('   ')).to be false
    end
  end

  describe '#to_s' do
    let(:client) { described_class.new(id: 1, full_name: 'John Doe', email: 'john@example.com') }

    it 'returns formatted string representation' do
      expect(client.to_s).to eq('ID: 1, Name: John Doe, Email: john@example.com')
    end
  end

  describe '#to_h' do
    let(:client) { described_class.new(id: 1, full_name: 'John Doe', email: 'john@example.com') }

    it 'returns hash representation' do
      expected_hash = {
        id: 1,
        full_name: 'John Doe',
        email: 'john@example.com'
      }
      
      expect(client.to_h).to eq(expected_hash)
    end
  end
end