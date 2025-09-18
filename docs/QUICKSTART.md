# Quick Start Guide

## 5-Minute Setup

### 1. Clone the Repository

```bash
git clone https://github.com/nhffgjrsfgh/NovaIntent.git
cd NovaIntent
```

### 2. Install Dependencies

```bash
# Install Foundry
curl -L https://foundry.paradigm.xyz | bash
foundryup

# Install project dependencies
forge install
```

### 3. Run Tests

```bash
forge test
```

### 4. Deploy Locally

```bash
# Start local node
anvil

# In another terminal
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast
```

## Next Steps

- Read [ARCHITECTURE.md](../ARCHITECTURE.md) to understand the system
- Check [EXAMPLES.md](./EXAMPLES.md) for code examples
- See [DEPLOYMENT.md](./DEPLOYMENT.md) for mainnet deployment
- Join our community channels

## For Solvers

1. Review [SOLVER_GUIDE.md](./SOLVER_GUIDE.md)
2. Stake ETH via SolverStaking contract
3. Start monitoring intents
4. Begin bidding on auctions

## For DApp Developers

1. Review [INTEGRATION.md](./INTEGRATION.md)
2. Install SDK (coming soon)
3. Submit test intents
4. Monitor execution

## Getting Help

- [FAQ](./FAQ.md) - Common questions
- [GitHub Issues](https://github.com/nhffgjrsfgh/NovaIntent/issues)
- [Discord](#) - Coming soon

Happy building! 🚀

