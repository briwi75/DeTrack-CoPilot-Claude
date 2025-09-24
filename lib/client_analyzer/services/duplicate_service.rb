module ClientAnalyzer
  module Services
    class DuplicateService
      attr_reader :clients

      def initialize(clients)
        @clients = clients
      end

      def find_duplicate_emails
        email_groups = group_clients_by_email
        duplicate_groups = select_duplicate_groups(email_groups)
        
        DuplicateResult.new(
          total_duplicate_emails: duplicate_groups.length,
          total_duplicate_clients: duplicate_groups.values.flatten.length,
          duplicate_groups: duplicate_groups
        )
      end

      private

      def group_clients_by_email
        clients.group_by do |client|
          normalize_email(client.email)
        end
      end

      def select_duplicate_groups(email_groups)
        email_groups.select { |email, clients| clients.length > 1 }
      end

      def normalize_email(email)
        return '' if email.nil?
        
        email.downcase.strip
      end
    end

    class DuplicateResult
      attr_reader :total_duplicate_emails, :total_duplicate_clients, :duplicate_groups

      def initialize(total_duplicate_emails:, total_duplicate_clients:, duplicate_groups:)
        @total_duplicate_emails = total_duplicate_emails
        @total_duplicate_clients = total_duplicate_clients
        @duplicate_groups = duplicate_groups
      end

      def has_duplicates?
        total_duplicate_emails > 0
      end

      def to_h
        {
          total_duplicate_emails: total_duplicate_emails,
          total_duplicate_clients: total_duplicate_clients,
          duplicate_groups: duplicate_groups.transform_values { |clients| clients.map(&:to_h) }
        }
      end
    end
  end
end