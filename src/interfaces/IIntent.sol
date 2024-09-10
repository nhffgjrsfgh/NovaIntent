// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title IIntent
 * @notice Interface defining the core Intent data structure and related types
 */
interface IIntent {
    /// @notice Status of an intent in its lifecycle
    enum IntentStatus {
        Pending,      // Intent submitted, waiting for solver bids
        Auctioning,   // Solver auction in progress
        Executing,    // Winner selected, execution in progress
        Completed,    // Successfully executed
        Cancelled,    // Cancelled by user
        Failed        // Execution failed
    }

    /// @notice Core intent data structure
    struct Intent {
        bytes32 intentId;           // Unique intent identifier
        address user;               // User who created the intent
        uint256 nonce;              // Replay protection nonce
        uint256 deadline;           // Expiration timestamp
        bytes targetData;           // Encoded target call data
        address[] allowedSolvers;   // Whitelisted solvers (empty = all)
        uint256 maxFee;             // Maximum fee user is willing to pay
        IntentStatus status;        // Current status
        uint256 createdAt;          // Creation timestamp
    }

    /// @notice Intent submission event
    event IntentSubmitted(
        bytes32 indexed intentId,
        address indexed user,
        uint256 deadline,
        uint256 maxFee
    );

    /// @notice Intent cancellation event
    event IntentCancelled(bytes32 indexed intentId, address indexed user);

    /// @notice Intent status update event
    event IntentStatusUpdated(
        bytes32 indexed intentId,
        IntentStatus oldStatus,
        IntentStatus newStatus
    );
}

