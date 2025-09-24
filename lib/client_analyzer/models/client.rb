module ClientAnalyzer
  class Client
    attr_reader :id, :full_name, :email

    def initialize(id:, full_name:, email:)
      @id = id
      @full_name = full_name
      @email = email
    end

    def ==(other)
      return false unless other.is_a?(Client)
      
      id == other.id &&
        full_name == other.full_name &&
        email == other.email
    end

    def to_s
      "ID: #{id}, Name: #{full_name}, Email: #{email}"
    end

    def to_h
      {
        id: id,
        full_name: full_name,
        email: email
      }
    end

    # Factory method to create Client from hash
    def self.from_hash(data)
      new(
        id: data['id'] || data[:id],
        full_name: data['full_name'] || data[:full_name],
        email: data['email'] || data[:email]
      )
    end

    def matches_name?(query)
      return false if query.nil? || query.strip.empty?
      
      full_name.downcase.include?(query.downcase.strip)
    end
  end
end