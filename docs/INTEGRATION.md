# Integration Guide

## For DApps

### Adding NovaIntent to Your DApp

```javascript
import { IntentGateway } from '@novaintent/sdk';

const gateway = new IntentGateway(GATEWAY_ADDRESS);

// Create and submit intent
const intent = {
    user: userAddress,
    nonce: await gateway.userNonces(userAddress),
    deadline: Date.now() + 3600000,
    targetData: encodeIntentData(yourData),
    maxFee: ethers.utils.parseEther("0.1")
};

const signature = await signIntent(intent, signer);
await gateway.submitIntent(intent, signature);
```

### Monitoring Intent Status

```javascript
gateway.on("IntentSubmitted", (intentId, user) => {
    console.log(`Intent ${intentId} submitted`);
});

gateway.on("IntentExecuted", (intentId, solver, success) => {
    console.log(`Intent ${intentId} executed: ${success}`);
});
```

## For Solvers

### Running a Solver Bot

```javascript
// Listen for new intents
intentGateway.on("IntentSubmitted", async (intentId) => {
    const intent = await gateway.getIntent(intentId);
    
    // Evaluate intent
    if (canFulfill(intent)) {
        await bidOnIntent(intentId, intent);
    }
});

// Bidding process
async function bidOnIntent(intentId, intent) {
    // Calculate optimal bid
    const fee = calculateFee(intent);
    const gasEstimate = estimateGas(intent);
    const salt = generateSalt();
    
    // Commit
    const commitment = createCommitment(solver, fee, gasEstimate, salt);
    await auctionManager.commitBid(intentId, commitment);
    
    // Wait for reveal phase
    await waitForRevealPhase();
    
    // Reveal
    await auctionManager.revealBid(intentId, fee, gasEstimate, salt);
}
```

## SDK (Coming Soon)

NovaIntent SDK will provide:
- TypeScript/JavaScript helpers
- React hooks
- Intent builders
- Event listeners
- Solver utilities

## API Reference

See [API.md](./API.md) for complete contract API documentation.

## Examples

See [EXAMPLES.md](./EXAMPLES.md) for code examples.

## Support

- GitHub Issues
- Discord #integrations
- Email: integrations@novaintent.xyz (TBA)

