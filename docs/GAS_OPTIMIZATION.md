# Gas Optimization Guide

## Overview

This document outlines gas optimization strategies used in NovaIntent.

## Storage Optimization

### Pack Variables
```solidity
// Good: Packed into single slot
struct Efficient {
    uint128 value1;
    uint128 value2;
    bool flag;
}

// Bad: Multiple slots
struct Inefficient {
    uint256 value1;
    bool flag;
    uint256 value2;
}
```

### Use Immutable/Constant
- Constants: Compile-time values
- Immutables: Set once in constructor
- Both avoid SLOAD operations

## Function Optimization

### External vs Public
Use `external` for functions only called externally. Saves gas on array parameters.

### View/Pure Functions
Mark functions as `view` or `pure` when possible.

### Short-Circuit Evaluation
```solidity
// Cheaper first
require(cheapCheck && expensiveCheck, "Failed");
```

## Loop Optimization

### Cache Array Length
```solidity
uint256 length = array.length;
for (uint256 i = 0; i < length; i++) {
    // operations
}
```

### Unchecked Increments
```solidity
for (uint256 i; i < length;) {
    // operations
    unchecked { ++i; }
}
```

## Event Optimization

Use indexed parameters wisely (max 3).

## Custom Errors

Prefer custom errors over require strings (Solidity 0.8.4+).

## Current Optimizations

1. **IntentGateway**: Immutable domain separator
2. **AuctionManager**: Packed auction struct
3. **ExecutionRouter**: Reentrancy guard pattern
4. **ReputationRegistry**: Weighted average calculation
5. **SolverStaking**: Minimal storage updates

## Gas Reports

Run `forge test --gas-report` to see current gas usage.

## Target Metrics

- Intent submission: <100k gas
- Bid commit: <50k gas
- Bid reveal: <60k gas
- Execution: Variable (depends on target)
- Settlement: <150k gas

