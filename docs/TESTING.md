# Testing Guide

## Running Tests

### All Tests
```bash
forge test
```

### Verbose Output
```bash
forge test -vvv
```

### Gas Report
```bash
forge test --gas-report
```

### Specific Test
```bash
forge test --match-test testFunctionName
```

### Specific Contract
```bash
forge test --match-contract IntentGatewayTest
```

## Test Coverage

```bash
forge coverage
```

## Test Structure

Tests are organized by contract:
- `IntentGateway.t.sol` - Gateway tests
- `AuctionManager.t.sol` - Auction tests
- `ExecutionRouter.t.sol` - Execution tests
- `ReputationRegistry.t.sol` - Reputation tests
- `SolverStaking.t.sol` - Staking tests
- `SettlementModule.t.sol` - Settlement tests
- `Integration.t.sol` - End-to-end tests
- `Libraries.t.sol` - Library tests

## Writing Tests

### Basic Template

```solidity
contract MyContractTest is Test {
    MyContract public myContract;
    
    function setUp() public {
        myContract = new MyContract();
    }
    
    function testFunction() public {
        // Test implementation
    }
}
```

### Using Test Helpers

```solidity
import {Helpers} from "./Helpers.t.sol";

contract MyTest is Helpers {
    function testWithHelpers() public {
        IIntent.Intent memory intent = createSampleIntent(user, 0);
        // Use the helper-created intent
    }
}
```

## Best Practices

1. **Test Both Success and Failure Cases**
2. **Use Descriptive Test Names**
3. **Keep Tests Isolated**
4. **Test Edge Cases**
5. **Mock External Dependencies**

## CI/CD

Tests run automatically on:
- Push to main/develop
- Pull requests
- Manual trigger

See `.github/workflows/test.yml` for configuration.

