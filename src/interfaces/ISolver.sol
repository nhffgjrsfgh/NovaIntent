// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ISolver
 * @notice Interface for solver-related structures and events
 */
interface ISolver {
    /// @notice Solver bid information
    struct Bid {
        address solver;            // Solver address
        bytes32 commitmentHash;    // Hash of bid commitment
        uint256 proposedFee;       // Proposed execution fee
        uint256 gasEstimate;       // Estimated gas cost
        uint256 timestamp;         // Bid submission time
        bool revealed;             // Whether bid has been revealed
    }

    /// @notice Solver reputation data
    struct SolverReputation {
        uint256 totalExecutions;   // Total number of executions
        uint256 successfulExecutions; // Number of successful executions
        uint256 failedExecutions;  // Number of failed executions
        uint256 totalGasSaved;     // Cumulative gas saved
        uint256 averageSlippage;   // Average slippage (basis points)
        uint256 stakeAmount;       // Current stake amount
        bool isActive;             // Whether solver is active
    }

    /// @notice Bid committed event
    event BidCommitted(
        bytes32 indexed intentId,
        address indexed solver,
        bytes32 commitmentHash
    );

    /// @notice Bid revealed event
    event BidRevealed(
        bytes32 indexed intentId,
        address indexed solver,
        uint256 proposedFee,
        uint256 gasEstimate
    );

    /// @notice Solver selected as winner
    event SolverSelected(
        bytes32 indexed intentId,
        address indexed solver,
        uint256 fee
    );
}

