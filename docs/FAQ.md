# Frequently Asked Questions (FAQ)

## General

### What is NovaIntent?

NovaIntent is a decentralized intent-routing protocol that allows users to express "what they want" instead of "how to execute it". Solvers compete to fulfill these intents optimally.

### Which networks does NovaIntent support?

Currently supports:
- Arbitrum (Mainnet & Sepolia)
- Base (Mainnet & Sepolia)

### Is NovaIntent audited?

The protocol is currently undergoing security audits. Check SECURITY.md for the latest status.

## For Users

### How do I submit an intent?

1. Create intent parameters
2. Sign with EIP-712
3. Submit to IntentGateway contract
4. Wait for solver execution

### What fees do I pay?

- Execution fee (bid by solver)
- Protocol fee (0.5% of execution fee)

### Can I cancel my intent?

Yes, intents can be cancelled if they haven't been executed yet using the `cancelIntent()` function.

### How long does execution take?

Typical flow:
- Commit phase: 5 minutes
- Reveal phase: 3 minutes
- Execution: Immediate after winner selection

## For Solvers

### How do I become a solver?

1. Stake minimum 1 ETH
2. Register with the protocol
3. Start bidding on intents

### What are the risks?

- Slashing for failed executions (10% of stake)
- Gas costs
- Opportunity cost of locked capital

### How do I improve my reputation?

- Execute intents successfully
- Minimize gas usage
- Reduce slippage
- Respond quickly to auctions

### Can I unstake immediately?

No, unstaking requires a 7-day waiting period after requesting.

## Technical

### What is EIP-712?

EIP-712 is a standard for signing typed structured data, providing better security and UX than raw message signing.

### Why use commit-reveal auctions?

To prevent frontrunning and ensure fair bidding among solvers.

### Is the protocol upgradeable?

Current version uses immutable contracts. Future versions may implement upgradeability.

### What happens if no solver bids?

The intent will timeout after the deadline. No execution occurs.

## Economics

### How do solvers make money?

Solvers earn execution fees from users, minus gas costs. Efficient solvers can earn bonuses.

### What's the protocol fee used for?

Protocol fees fund:
- Development
- Audits
- Infrastructure
- Community initiatives

### Are there incentives for early solvers?

Yes, early solvers can build reputation and capture market share.

## Security

### How is my intent protected?

- EIP-712 signatures
- Nonce-based replay protection
- Deadline enforcement
- Whitelisting support

### What if a solver acts maliciously?

- Solvers are slashed for failures
- Reputation system tracks performance
- Staking requirement ensures accountability

### Can intents be front-run?

No, the commit-reveal mechanism prevents frontrunning.

## Support

### Where can I get help?

- GitHub Issues
- Discord community
- Documentation
- Email support (TBA)

### How do I report a bug?

See CONTRIBUTING.md for bug report guidelines.

### Is there a bug bounty?

Yes, details in SECURITY.md.

## Development

### How can I contribute?

See CONTRIBUTING.md for contribution guidelines.

### What's the testing coverage?

Run `forge coverage` to see current coverage metrics.

### Are there development grants?

Grant program details coming soon.

## Roadmap

### What's next for NovaIntent?

Planned features:
- ZK-assisted private intents
- Multi-chain routing
- Conditional intents
- Enhanced solver tools

### When is mainnet launch?

After successful audits and testnet validation. Target: Q2 2025.

### Will there be a token?

Token plans TBD. Follow announcements for updates.

## Comparisons

### How is this different from CoW Protocol?

NovaIntent offers:
- Multi-chain support
- More flexible intent expressions
- Enhanced solver marketplace
- Different auction mechanics

### How does it compare to Uniswap X?

Key differences:
- Chain support
- Solver requirements
- Fee structure
- Governance model

## Troubleshooting

### My transaction failed

Common causes:
- Insufficient gas
- Intent expired
- Invalid parameters
- Network congestion

### Solver not winning bids

Check:
- Fee competitiveness
- Response time
- Reputation score
- Stake amount

### Contract interaction errors

Verify:
- Correct contract addresses
- Proper approvals
- Valid parameters
- Sufficient gas

---

*More questions? Join our community channels!*

