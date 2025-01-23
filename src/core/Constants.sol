// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Constants
 * @notice Protocol-wide constant values
 */
library Constants {
    // Time constants
    uint256 internal constant COMMIT_DURATION = 5 minutes;
    uint256 internal constant REVEAL_DURATION = 3 minutes;
    uint256 internal constant UNSTAKE_DELAY = 7 days;
    
    // Fee constants
    uint256 internal constant BASIS_POINTS = 10000;
    uint256 internal constant PROTOCOL_FEE = 50; // 0.5%
    uint256 internal constant BONUS_THRESHOLD = 500; // 5%
    
    // Staking constants
    uint256 internal constant MIN_STAKE = 1 ether;
    uint256 internal constant SLASH_RATE = 1000; // 10%
    
    // Reputation constants
    uint256 internal constant MIN_EXECUTIONS = 5;
    uint256 internal constant RELIABLE_THRESHOLD = 9000; // 90%
    
    // Version
    string internal constant VERSION = "1.0.0";
    string internal constant PROTOCOL_NAME = "NovaIntent";
}

