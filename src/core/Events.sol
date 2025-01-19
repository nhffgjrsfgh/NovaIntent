// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Events
 * @notice Centralized event definitions for the protocol
 */
library Events {
    // Intent Events
    event IntentCreated(bytes32 indexed intentId, address indexed user, uint256 deadline);
    event IntentUpdated(bytes32 indexed intentId, uint8 newStatus);
    
    // Auction Events
    event BidPlaced(bytes32 indexed intentId, address indexed solver);
    event WinnerSelected(bytes32 indexed intentId, address indexed solver, uint256 fee);
    
    // Execution Events
    event ExecutionStarted(bytes32 indexed intentId, address indexed solver);
    event ExecutionCompleted(bytes32 indexed intentId, bool success, uint256 gasUsed);
    
    // Reputation Events
    event ScoreUpdated(address indexed solver, uint256 newScore);
    
    // Staking Events
    event StakeModified(address indexed solver, uint256 newAmount);
    event SlashExecuted(address indexed solver, uint256 amount, string reason);
    
    // Settlement Events
    event FeesDistributed(bytes32 indexed intentId, uint256 solverReward, uint256 protocolFee);
}

