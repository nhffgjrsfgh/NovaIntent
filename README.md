# NovaIntent

Universal Intent Router & Solver Marketplace

[![Test](https://github.com/nhffgjrsfgh/NovaIntent/workflows/Test/badge.svg)](https://github.com/nhffgjrsfgh/NovaIntent/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Solidity](https://img.shields.io/badge/Solidity-0.8.20-blue)](https://soliditylang.org/)

## Overview

NovaIntent is a decentralized intent-routing and solver marketplace that allows users to express "what they want" (Intents) instead of "how to execute" (Transactions). Solvers compete to fulfill user intents through the most optimal execution path, measured by cost, slippage, privacy, and success rate.

## Features

- EIP-712 signed Intents with session scope and granular permissions
- Solver auction with commit-reveal mechanism for frontrun resistance
- Execution scoring engine (gas, price impact, liquidity depth, privacy)
- Fail-safe fallback execution (at least-one-solver guarantee)
- Solver staking, slashing, and reputation scoring
- Simulation → Execution → Settlement atomicity

## Architecture

```
[User / Wallet / AA]
        │
 (Signed Intent)
        │
        ▼
[IntentGateway.sol] ────────────┐
        │                       │
        ▼                       │
[AuctionManager.sol]   ─────────┘
        │
 (commit → reveal)
        │
        ▼
[ExecutionRouter.sol]
        │
   (best solver)
        │
        ▼
[Target DeFi / DEX / Bridge]
        │
        ▼
[Settlement & Scoring]
        │
        ▼
[ReputationRegistry.sol]
```

## Getting Started

For a quick setup, see [QUICKSTART.md](./docs/QUICKSTART.md).

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Node.js >= 16.x
- Solidity ^0.8.20
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/nhffgjrsfgh/NovaIntent.git
cd NovaIntent

# Install Foundry dependencies
forge install

# Install Node dependencies (optional)
npm install
```

### Build

```bash
# Using Foundry
forge build

# Using Makefile
make build
```

### Test

```bash
# Run all tests
forge test

# Run tests with verbosity
forge test -vvv

# Run tests with gas reporting
forge test --gas-report

# Using Makefile
make test
make test-v
make test-gas
```

### Deploy

```bash
# Set environment variables in .env file
cp .env.example .env

# Deploy to Arbitrum
make deploy-arbitrum

# Deploy to Base
make deploy-base
```

## Documentation

- [Architecture](./ARCHITECTURE.md) - System design and architecture
- [API Reference](./API.md) - Complete API documentation
- [Deployment Guide](./docs/DEPLOYMENT.md) - Deployment instructions
- [Solver Guide](./docs/SOLVER_GUIDE.md) - Guide for solver operators
- [Integration Guide](./docs/INTEGRATION.md) - DApp integration guide
- [Testing Guide](./docs/TESTING.md) - Testing documentation
- [Gas Optimization](./docs/GAS_OPTIMIZATION.md) - Gas optimization strategies
- [FAQ](./docs/FAQ.md) - Frequently asked questions
- [Glossary](./docs/GLOSSARY.md) - Terms and definitions

## Community

- [GitHub](https://github.com/nhffgjrsfgh/NovaIntent)
- [Contributing Guide](./CONTRIBUTING.md)
- [Code of Conduct](./CODE_OF_CONDUCT.md)
- [Security Policy](./SECURITY.md)

## License

MIT License - see [LICENSE](LICENSE) file for details

## Status

🚀 **Current Status**: Ready for testnet deployment  
📝 **Version**: 1.0.0  
🔒 **Security**: Audit pending  
📅 **Release Date**: September 24, 2025

## Acknowledgments

Built with ❤️ by the NovaIntent team and contributors.

See [ACKNOWLEDGMENTS.md](./ACKNOWLEDGMENTS.md) for detailed credits.

