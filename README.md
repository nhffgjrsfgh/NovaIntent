# NovaIntent

Universal Intent Router & Solver Marketplace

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

### Prerequisites

- Foundry
- Node.js >= 16.x
- Solidity ^0.8.20

### Installation

```bash
git clone https://github.com/nhffgjrsfgh/NovaIntent.git
cd NovaIntent
forge install
```

### Build

```bash
forge build
```

### Test

```bash
forge test
```

## License

MIT License - see [LICENSE](LICENSE) file for details

