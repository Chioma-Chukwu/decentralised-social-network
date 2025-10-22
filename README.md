# Decentralised Social Network

A community-owned social networking platform built on Stacks blockchain, empowering users with full control over their data, democratic governance, and transparent algorithmic operations.

## Overview

This project implements a decentralised social networking system that puts users first. Unlike traditional platforms that profit from user data and manipulate content visibility, this platform ensures:

- **User Sovereignty**: Complete control over personal data with full portability and deletion rights
- **Democratic Governance**: Community-driven decision-making on platform policies and algorithmic changes
- **Algorithm Transparency**: Open and understandable content promotion mechanisms
- **Privacy Protection**: Built-in tools and education for safe social networking
- **Creator Support**: Direct monetisation without platform fees or algorithmic suppression

## Smart Contracts

### user-sovereignty.clar

Manages the core user rights and governance mechanisms:

- **Personal Data Control**: Users maintain ownership and control of their data
- **Data Portability**: Export and migrate data freely between platforms
- **Deletion Rights**: Complete removal of personal data on request
- **Democratic Voting**: Community votes on platform policies and changes
- **Content Moderation**: Transparent, community-based moderation with appeals
- **Privacy Tools**: Built-in privacy protection mechanisms

### creator-economy.clar

Facilitates sustainable creator monetisation and support:

- **Direct Monetisation**: Creators receive payments without platform fees
- **Community Support**: Funding and collaboration tools for creators
- **Transparent Promotion**: Content visibility based on creator intent, not manipulation
- **Creator Education**: Resources and tools for sustainable content creation
- **No Algorithmic Suppression**: Fair content distribution without hidden penalties

## Features

### For Users
- Own your data completely
- Vote on platform changes
- Transparent content algorithms
- Enhanced privacy controls
- Community-driven moderation

### For Creators
- Zero platform fees
- Direct audience support
- Fair content promotion
- Collaboration tools
- Monetisation freedom

## Technical Architecture

Built using:
- **Clarity Smart Contracts**: Secure, decidable smart contract language
- **Stacks Blockchain**: Bitcoin-anchored layer for security
- **Clarinet**: Development and testing framework

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone https://github.com/Chioma-Chukwu/decentralised-social-network.git

# Navigate to project directory
cd decentralised-social-network

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Development

### Running Tests
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy
```

## Project Structure

```
decentralised-social-network/
├── contracts/
│   ├── user-sovereignty.clar
│   └── creator-economy.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── README.md
```

## Contributing

We welcome contributions! This is a community-owned platform, and your input matters.

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## License

MIT License - feel free to use this code to build your own decentralised social platforms.

## Vision

We believe social networking should serve people, not corporations. This platform demonstrates how blockchain technology can create truly user-owned, democratically governed social spaces where privacy is respected, creators are fairly compensated, and communities thrive.

## Contact

- GitHub: [@Chioma-Chukwu](https://github.com/Chioma-Chukwu)
- Issues: [GitHub Issues](https://github.com/Chioma-Chukwu/decentralised-social-network/issues)

---

Built with ❤️ by the community, for the community.
