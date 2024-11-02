// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ErrorCodes
 * @notice Centralized error codes and messages for the protocol
 */
library ErrorCodes {
    // General errors
    string internal constant INVALID_ADDRESS = "Invalid address";
    string internal constant UNAUTHORIZED = "Unauthorized";
    string internal constant ALREADY_EXISTS = "Already exists";
    string internal constant NOT_FOUND = "Not found";
    
    // Intent errors
    string internal constant INTENT_EXPIRED = "Intent expired";
    string internal constant INTENT_INVALID = "Invalid intent";
    string internal constant INTENT_CANCELLED = "Intent cancelled";
    string internal constant INVALID_SIGNATURE = "Invalid signature";
    string internal constant INVALID_NONCE = "Invalid nonce";
    
    // Auction errors
    string internal constant AUCTION_NOT_STARTED = "Auction not started";
    string internal constant AUCTION_ENDED = "Auction ended";
    string internal constant INVALID_BID = "Invalid bid";
    string internal constant NO_VALID_BIDS = "No valid bids";
    
    // Execution errors
    string internal constant EXECUTION_FAILED = "Execution failed";
    string internal constant INSUFFICIENT_GAS = "Insufficient gas";
    string internal constant REENTRANCY = "Reentrant call";
    
    // Staking errors
    string internal constant INSUFFICIENT_STAKE = "Insufficient stake";
    string internal constant NOT_STAKED = "Not staked";
    string internal constant UNSTAKE_DELAY = "Unstake delay not passed";
    
    // Settlement errors
    string internal constant ALREADY_SETTLED = "Already settled";
    string internal constant INSUFFICIENT_PAYMENT = "Insufficient payment";
    string internal constant TRANSFER_FAILED = "Transfer failed";
}

