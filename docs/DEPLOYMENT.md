# Deployment Guide

## Prerequisites

1. **Foundry Installation**
   ```bash
   curl -L https://foundry.paradigm.xyz | bash
   foundryup
   ```

2. **Environment Setup**
   ```bash
   cp .env.example .env
   # Edit .env with your values
   ```

3. **Required Environment Variables**
   - `PRIVATE_KEY`: Deployer private key
   - `ARBITRUM_RPC_URL`: Arbitrum RPC endpoint
   - `BASE_RPC_URL`: Base RPC endpoint
   - `TREASURY_ADDRESS`: Treasury wallet address
   - `ARBISCAN_API_KEY`: For contract verification
   - `BASESCAN_API_KEY`: For contract verification

## Deployment Steps

### 1. Local Testing

```bash
# Start local node
anvil

# In another terminal, deploy locally
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast
```

### 2. Testnet Deployment

#### Arbitrum Sepolia
```bash
forge script script/Deploy.s.sol \
  --rpc-url https://sepolia-rollup.arbitrum.io/rpc \
  --broadcast \
  --verify
```

#### Base Sepolia
```bash
forge script script/Deploy.s.sol \
  --rpc-url https://sepolia.base.org \
  --broadcast \
  --verify
```

### 3. Mainnet Deployment

**⚠️ WARNING: Ensure thorough testing before mainnet deployment**

#### Arbitrum Mainnet
```bash
forge script script/Deploy.s.sol \
  --rpc-url $ARBITRUM_RPC_URL \
  --broadcast \
  --verify \
  --slow
```

#### Base Mainnet
```bash
forge script script/Deploy.s.sol \
  --rpc-url $BASE_RPC_URL \
  --broadcast \
  --verify \
  --slow
```

## Post-Deployment

### 1. Verify Contracts

Contracts should auto-verify during deployment. If manual verification is needed:

```bash
forge verify-contract \
  --chain-id 42161 \
  --compiler-version v0.8.20 \
  CONTRACT_ADDRESS \
  src/core/IntentGateway.sol:IntentGateway \
  --etherscan-api-key $ARBISCAN_API_KEY
```

### 2. Initialize System

After deployment, run initialization:

```solidity
// Set up contract connections
intentGateway.setAuctionManager(auctionManagerAddress);
intentGateway.setExecutionRouter(executionRouterAddress);

// Authorize components
reputationRegistry.authorizeUpdater(settlementModuleAddress);
reputationRegistry.authorizeUpdater(executionRouterAddress);
solverStaking.authorizeSlasher(settlementModuleAddress);
```

### 3. Transfer Admin Rights

**Important**: Transfer admin to multisig for production

```solidity
intentGateway.transferAdmin(multisigAddress);
auctionManager.transferAdmin(multisigAddress);
// ... repeat for all contracts
```

## Contract Addresses

After deployment, save contract addresses:

### Arbitrum
```
IntentGateway:       0x...
AuctionManager:      0x...
ExecutionRouter:     0x...
ReputationRegistry:  0x...
SolverStaking:       0x...
SettlementModule:    0x...
```

### Base
```
IntentGateway:       0x...
AuctionManager:      0x...
ExecutionRouter:     0x...
ReputationRegistry:  0x...
SolverStaking:       0x...
SettlementModule:    0x...
```

## Troubleshooting

### Gas Issues
- Use `--slow` flag for congested networks
- Increase gas limit if needed: `--gas-limit 10000000`

### Verification Failures
- Check compiler version matches
- Ensure constructor arguments are correct
- Try manual verification if auto-verify fails

### RPC Issues
- Use alternative RPC endpoints
- Check RPC rate limits
- Verify network connectivity

## Security Checklist

- [ ] All contracts verified on block explorer
- [ ] Admin transferred to multisig
- [ ] Treasury address confirmed
- [ ] All authorizations set correctly
- [ ] Test transactions executed successfully
- [ ] Emergency pause mechanisms tested
- [ ] Monitor setup for contract events

## Monitoring

Set up monitoring for:
- Intent submissions
- Auction participation
- Execution success rates
- Slashing events
- Protocol fee collection

## Upgrade Strategy

Current deployment uses immutable contracts. Future upgrades require:
1. Deploy new contract versions
2. Migrate state if necessary
3. Update frontend to use new addresses
4. Deprecate old contracts gracefully

## Support

For deployment issues:
- Check GitHub Issues
- Review documentation
- Contact team on Discord

