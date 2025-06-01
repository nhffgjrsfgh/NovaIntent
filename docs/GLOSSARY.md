# Glossary

## Terms

### Intent
A user's desired outcome expressed as a high-level goal rather than specific transaction steps. Example: "Swap 1 ETH for USDC with minimal slippage."

### Solver
An entity that competes to fulfill user intents by finding and executing optimal execution paths.

### Commit-Reveal
A two-phase auction mechanism where solvers first commit to hidden bids, then reveal them after the commit phase ends. Prevents frontrunning.

### EIP-712
Ethereum Improvement Proposal 712 - A standard for typed structured data hashing and signing, providing better UX and security.

### Intent ID
Unique identifier for each intent, generated from user address, nonce, and timestamp.

### Nonce
A number used once to prevent replay attacks. Increments with each intent submission.

### Auction Phase
The period during which solvers can bid on fulfilling an intent. Consists of commit and reveal phases.

### Reputation Score
A metric (0-10000) representing a solver's historical performance, success rate, and reliability.

### Slashing
Penalty mechanism where a portion of a solver's stake is confiscated for failed executions or malicious behavior.

### Stake
ETH deposited by solvers as collateral to participate in the protocol. Minimum: 1 ETH.

### Settlement
Final phase where execution fees are distributed to the winning solver and protocol treasury.

### Gas Estimate
Predicted computational cost of executing an intent, used in bid evaluation.

### Basis Points
Unit of measurement equal to 0.01%. Used for fees and slippage calculations. 10000 basis points = 100%.

### Domain Separator
EIP-712 construct that prevents signature replay across different chains or contracts.

### Whitelist
Optional list of approved solvers who can bid on specific intents.

### MEV (Maximal Extractable Value)
Profit extractable by reordering, including, or excluding transactions within blocks.

### Frontrunning
Act of placing a transaction ahead of a known pending transaction to profit from its execution.

### Reentrancy
Attack pattern where a malicious contract calls back into the original contract before the first execution completes.

### Immutable
Contract property where code cannot be changed after deployment.

### Protocol Fee
Small percentage (0.5%) of execution fees collected by the protocol for operations and development.

### Bonus
Additional reward (up to 5%) given to solvers who significantly exceed performance expectations.

### Execution Router
Contract responsible for routing intent execution to winning solvers.

### Intent Gateway
Entry point contract where users submit signed intents.

### Auction Manager
Contract managing the commit-reveal auction process for solver bidding.

### Reputation Registry
Contract tracking solver performance metrics and calculating reputation scores.

### Solver Staking
Contract managing solver stake deposits, withdrawals, and slashing.

### Settlement Module
Contract handling final payment distribution and reputation updates.

## Abbreviations

- **AA**: Account Abstraction
- **ERC**: Ethereum Request for Comments
- **DEX**: Decentralized Exchange
- **DeFi**: Decentralized Finance
- **TVL**: Total Value Locked
- **APY**: Annual Percentage Yield
- **RPC**: Remote Procedure Call
- **ABI**: Application Binary Interface
- **EOA**: Externally Owned Account

## Technical Terms

### Solidity
Programming language for writing smart contracts on Ethereum and EVM chains.

### Foundry
Fast, portable toolkit for Ethereum application development written in Rust.

### Hardhat
Ethereum development environment for compiling, deploying, testing, and debugging.

### TheGraph
Indexing protocol for querying blockchain data using GraphQL.

### LayerZero
Protocol for cross-chain messaging and interoperability.

### UUPS
Universal Upgradeable Proxy Standard - Pattern for upgradeable contracts.

### Multisig
Multi-signature wallet requiring multiple approvals for transactions.

### Timelock
Delay mechanism requiring a waiting period before executing governance actions.

---

*Last Updated: 2025-06-01*

