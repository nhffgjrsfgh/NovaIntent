// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title IExecutionRouter
 * @notice Interface for the Execution Router
 */
interface IExecutionRouter {
    /**
     * @notice Execute an intent
     * @param intentId The intent ID to execute
     * @param callData The encoded execution call data
     */
    function execute(bytes32 intentId, bytes[] memory callData) external;

    /**
     * @notice Simulate execution
     * @param intentId The intent ID
     * @param callData The call data
     * @return success Whether simulation succeeded
     */
    function simulateExecution(
        bytes32 intentId,
        bytes[] memory callData
    ) external view returns (bool success);

    /**
     * @notice Check if intent has been executed
     * @param intentId The intent ID
     * @return Whether the intent has been executed
     */
    function isExecuted(bytes32 intentId) external view returns (bool);
}

