# Client Analyzer

A Ruby command-line application for analyzing client data from a JSON dataset. The application provides functionality to search for clients by name and identify duplicate email addresses.

## Features

- **Name Search**: Search for clients whose names partially match a given query (case-insensitive)
- **Duplicate Detection**: Find and list clients with identical email addresses
- **Robust Error Handling**: Comprehensive error handling for network issues, invalid data, and user input
- **Extensible Architecture**: Well-structured codebase following SOLID principles

## Setup and Installation

### Prerequisites

- Ruby 3.4.6 (managed via rbenv - recommended)
- Bundler gem
- Xcode Command Line Tools (for macOS users)

### Installation Steps

1. **Install Ruby version manager (first time setup):**
   ```bash
   # Install rbenv via Homebrew (macOS)
   brew install rbenv ruby-build
   
   # Add rbenv to your shell
   echo 'eval "$(rbenv init - zsh)"' >> ~/.zshrc
   # or for bash: echo 'eval "$(rbenv init - bash)"' >> ~/.bashrc
   
   # Restart your terminal or source your shell config
   source ~/.zshrc  # or source ~/.bashrc
   ```

2. **Install Ruby 3.4.6:**
   ```bash
   rbenv install 3.4.6
   rbenv global 3.4.6  # or use 'rbenv local 3.4.6' for project-specific
   ```

3. **Clone and setup the project:**
   ```bash
   cd DeTrack-Test-CoPilot
   
   # Ruby version will be automatically selected from .ruby-version file
   gem install bundler
   bundle install
   ```

4. Make the executable file executable (Unix/macOS):
   ```bash
   chmod +x client_analyzer
   ```

## Usage

The application provides two main commands. **Note:** All commands must be prefixed with `bundle exec` to ensure the correct gems are loaded.

### Search for Clients by Name

Search for clients whose names contain the specified query string:

```bash
bundle exec ./client_analyzer search "John"
```

**Examples:**
```bash
# Single word search (quotes optional)
bundle exec ./client_analyzer search Smith
bundle exec ./client_analyzer search "Smith"

# Multi-word search (quotes required)  
bundle exec ./client_analyzer search "John Doe"
bundle exec ./client_analyzer search "Jane Smith"

# Case-insensitive search
bundle exec ./client_analyzer search "jane"

# Partial name matching
bundle exec ./client_analyzer search "Doe"
```

**Search Rules:**
- Minimum 2 characters required
- Case-insensitive matching
- Partial name matching supported
- Leading/trailing whitespace is ignored
- **Quotes required only for multi-word searches**

### Find Duplicate Email Addresses

Identify clients who share the same email address:

```bash
bundle exec ./client_analyzer duplicates
```

**Features:**
- Case-insensitive email comparison
- Groups all clients with identical emails
- Shows summary statistics
- Handles email normalization (whitespace trimming)

### Additional Options

**Custom Data Source:**
```bash
bundle exec ./client_analyzer --url "https://your-custom-url.com/data.json" search "John"
```

**Version Information:**
```bash
bundle exec ./client_analyzer version
```

**Help:**
```bash
bundle exec ./client_analyzer help
bundle exec ./client_analyzer help search
bundle exec ./client_analyzer help duplicates
```

## Running Tests

The application includes comprehensive automated tests covering:

- Unit tests for all classes and methods
- Integration tests for CLI functionality  
- Edge cases and negative scenarios
- Error handling and validation
- **Test Coverage: 98.38% (182/185 lines)**

Run the test suite:

```bash
bundle exec rspec
```

Run tests with detailed output:
```bash
bundle exec rspec --format documentation
```

Run specific test files:
```bash
bundle exec rspec spec/models/client_spec.rb
bundle exec rspec spec/services/
```

View test coverage report:
```bash
bundle exec rspec
open coverage/index.html  # Opens HTML coverage report
```

## Troubleshooting

### "cannot load such file -- thor (LoadError)"

If you see this error when running commands:
```
<internal:...>:139:in 'require': cannot load such file -- thor (LoadError)
```

**Solution:** Always use `bundle exec` before running the application:
```bash
# ❌ Wrong - will cause LoadError
./client_analyzer search "John"

# ✅ Correct - loads gems properly  
bundle exec ./client_analyzer search "John"
```

**Why:** `bundle exec` ensures Ruby uses the gems installed by Bundler rather than system gems.

## Project Structure

```
├── Gemfile                           # Gem dependencies
├── README.md                         # This file
├── client_analyzer                   # Main executable
├── lib/
│   ├── client_analyzer.rb           # Main module loader
│   └── client_analyzer/
│       ├── version.rb               # Version information
│       ├── cli.rb                   # Command-line interface
│       ├── models/
│       │   └── client.rb            # Client data model
│       └── services/
│           ├── data_fetcher.rb      # HTTP data retrieval
│           ├── search_service.rb    # Name search functionality
│           └── duplicate_service.rb # Duplicate detection
└── spec/                            # Test suite
    ├── spec_helper.rb
    ├── cli_spec.rb
    ├── models/
    │   └── client_spec.rb
    └── services/
        ├── data_fetcher_spec.rb
        ├── search_service_spec.rb
        └── duplicate_service_spec.rb
```

## Design Decisions and Assumptions

### Architecture Decisions

1. **Modular Design**: Separated concerns into distinct service classes following Single Responsibility Principle
2. **Command Pattern**: Used Thor gem for CLI to provide clean command structure and help documentation
3. **Model-Service Architecture**: Clean separation between data models and business logic
4. **Dependency Injection**: Services accept their dependencies, making testing easier

### Data Assumptions

1. **JSON Structure**: Assumes each client has `id`, `full_name`, and `email` fields
2. **Data Validation**: All required fields must be present and non-null
3. **Email Normalization**: Email comparison is case-insensitive with whitespace trimming
4. **Name Searching**: Full name field contains the complete name for searching

### Error Handling Assumptions

1. **Network Resilience**: Application gracefully handles network timeouts and HTTP errors
2. **Data Validation**: Invalid or malformed data results in clear error messages
3. **User Input**: Input validation provides helpful feedback for incorrect usage

### Performance Assumptions

1. **Dataset Size**: Designed for moderate-sized datasets (hundreds to thousands of records)
2. **Memory Usage**: Loads entire dataset into memory for fast searching
3. **Search Algorithm**: Simple linear search suitable for expected dataset size

## Known Limitations

### Current Limitations

1. **Memory Usage**: Entire dataset loaded into memory - not suitable for very large datasets (millions of records)
2. **Search Algorithm**: Linear search O(n) - could be optimized with indexing for large datasets  
3. **Network Timeouts**: Uses Ruby's default HTTP timeout settings
4. **Data Persistence**: No local caching - fetches data on every command execution
5. **Concurrent Access**: No handling of concurrent data modifications during execution
6. **Unicode Handling**: Basic string matching may not handle complex Unicode normalization
7. **Output Format**: Currently only supports human-readable text output

### Edge Cases

1. **Empty Dataset**: Handled with appropriate error message
2. **All Duplicate Emails**: Will show all clients as duplicates
3. **Case Variations**: Both name search and email duplicate detection are case-insensitive
   - Search for "john" finds "John Doe", "JOHN SMITH", etc.
   - Emails "user@domain.com" and "USER@DOMAIN.COM" are treated as duplicates
4. **Special Characters**: Names with special characters are supported but not specially normalized
5. **Very Long Names**: No explicit length limits on name fields

## Areas for Future Improvement

### Architecture Enhancements

1. **Database Integration**
   - Add support for database backends (PostgreSQL, MySQL, SQLite)
   - Implement connection pooling and query optimization
   - Add data persistence and caching layers

2. **Performance Optimizations**
   - Implement search indexing (full-text search, Elasticsearch integration)
   - Add pagination for large result sets
   - Introduce streaming/chunked data processing for large datasets
   - Add memoization for repeated searches

3. **Caching Strategy**
   - Local file-based caching with TTL
   - Redis integration for distributed caching
   - Smart cache invalidation strategies

4. **Configuration Management**
   - YAML/JSON configuration files
   - Environment-specific configurations
   - Runtime configuration validation

### Feature Enhancements

1. **Advanced Search Capabilities**
   - Fuzzy string matching (Levenshtein distance)
   - Regular expression support
   - Multi-field search (name + email + id)
   - Search by date ranges, if timestamp fields added
   - Boolean search operators (AND, OR, NOT)

2. **Output Format Options**
   - JSON output format for API integration
   - CSV export functionality  
   - XML output support
   - Configurable output templates

3. **Data Analysis Features**
   - Email domain analysis and statistics
   - Name frequency analysis
   - Data quality reports (missing fields, invalid formats)
   - Export functionality for analysis results

4. **Enhanced Duplicate Detection**
   - Fuzzy duplicate detection (similar names, typos)
   - Phonetic matching algorithms
   - Configurable similarity thresholds
   - Duplicate merge suggestions

### User Experience Improvements

1. **Interactive Mode**
   - REPL-style interactive shell
   - Command history and auto-completion
   - Progressive search (search-as-you-type)

2. **Better Error Handling**
   - Detailed error codes and categorization
   - Suggested fixes for common errors
   - Retry mechanisms with exponential backoff
   - Graceful degradation for partial failures

3. **Logging and Monitoring**
   - Structured logging (JSON logs)
   - Performance metrics collection
   - Health check endpoints
   - Integration with monitoring systems

4. **Internationalization**
   - Support for multiple languages
   - Locale-specific name sorting
   - Unicode normalization for international names

### Technical Improvements

1. **Testing Enhancements**
   - Property-based testing with random data generation
   - Performance/load testing suite
   - Integration tests with real API endpoints
   - Contract testing for API compliance

2. **Security Features**
   - Input sanitization and validation
   - Rate limiting for API calls
   - API key authentication support
   - Data encryption at rest and in transit

3. **Deployment and Operations**
   - Docker containerization
   - Kubernetes deployment manifests
   - CI/CD pipeline configuration
   - Automated dependency security scanning

4. **API Development**
   - REST API wrapper around core functionality
   - GraphQL API for flexible queries
   - Webhook support for real-time updates
   - API documentation and OpenAPI specs

5. **Monitoring and Observability**
   - Application metrics (response times, error rates)
   - Distributed tracing support
   - Health check endpoints
   - Performance profiling capabilities

These improvements would transform the application from a simple CLI tool into a robust, production-ready client data analysis platform suitable for enterprise use cases.