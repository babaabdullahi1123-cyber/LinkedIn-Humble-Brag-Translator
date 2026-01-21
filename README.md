# LinkedIn Humble Brag Translator

A blockchain-based system that translates corporate humble-brags into honest statements while analyzing buzzword density and generating motivational content.

## Overview

This project consists of two smart contracts built with Clarity for the Stacks blockchain:

1. **Corporate Buzzword Density Analyzer** - Measures synergy-per-sentence ratio and thought-leadership quotient
2. **Fake Motivation Post Generator** - Creates inspirational quotes over stock photos of people climbing mountains

## Description

The LinkedIn Humble Brag Translator converts phrases like "I'm honored and humbled" into their true meaning: "Look at me, I'm amazing." This system provides a transparent, blockchain-based solution for decoding corporate speak and measuring the authenticity of professional posts.

## Features

### Corporate Buzzword Density Analyzer
- Track and analyze buzzword usage in posts
- Calculate synergy-per-sentence ratios
- Measure thought-leadership quotients
- Store historical analysis data on-chain
- Query buzzword density by post ID or user

### Fake Motivation Post Generator
- Generate inspirational quotes on-chain
- Associate quotes with mountain photo themes
- Track generation history
- Random quote selection from curated library
- User-specific quote generation tracking

## Smart Contracts

### `corporate-buzzword-density-analyzer.clar`
Analyzes and scores professional posts based on corporate jargon density. Provides metrics for synergy ratios and thought-leadership measurements.

### `fake-motivation-post-generator.clar`
Generates motivational content with associated visual themes. Maintains a library of inspirational quotes and tracks generation patterns.

## Technical Details

- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet Test Suite

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/babaabdullahi1123-cyber/LinkedIn-Humble-Brag-Translator.git

# Navigate to project directory
cd LinkedIn-Humble-Brag-Translator

# Check contracts syntax
clarinet check

# Run tests
clarinet test
```

## Usage

### Analyzing Buzzword Density

```clarity
;; Submit a post for analysis
(contract-call? .corporate-buzzword-density-analyzer analyze-post "post-content" u100)

;; Retrieve analysis results
(contract-call? .corporate-buzzword-density-analyzer get-analysis u1)
```

### Generating Motivational Posts

```clarity
;; Generate a motivational quote
(contract-call? .fake-motivation-post-generator generate-quote "mountain-climb")

;; Retrieve generated quote
(contract-call? .fake-motivation-post-generator get-quote u1)
```

## Development

### Project Structure

```
LinkedIn-Humble-Brag-Translator/
├── contracts/
│   ├── corporate-buzzword-density-analyzer.clar
│   └── fake-motivation-post-generator.clar
├── tests/
│   ├── corporate-buzzword-density-analyzer.test.ts
│   └── fake-motivation-post-generator.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Running Tests

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check

# Open Clarinet console
clarinet console
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Contact

GitHub: [@babaabdullahi1123-cyber](https://github.com/babaabdullahi1123-cyber)

## Acknowledgments

- Built with Clarinet
- Powered by Stacks blockchain
- Inspired by the art of corporate translation
