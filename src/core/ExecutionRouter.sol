// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IIntent} from "../interfaces/IIntent.sol";
import {IntentGateway} from "./IntentGateway.sol";
import {AuctionManager} from "./AuctionManager.sol";

/**
 * @title ExecutionRouter
 * @notice Routes and executes intents through winning solvers
 * @dev Implements reentrancy protection and execution validation
 */
contract ExecutionRouter {
    // References
    IntentGateway public immutable intentGateway;
    AuctionManager public immutable auctionManager;

    // Reentrancy guard
    uint256 private constant NOT_ENTERED = 1;
    uint256 private constant ENTERED = 2;
    uint256 private _status;

    // Execution tracking
    struct Execution {
        bytes32 intentId;
        address solver;
        uint256 executedAt;
        bool success;
        uint256 gasUsed;
    }

    mapping(bytes32 => Execution) public executions;

    // Events
    event IntentExecuted(
        bytes32 indexed intentId,
        address indexed solver,
        bool success,
        uint256 gasUsed
    );

    event ExecutionFailed(
        bytes32 indexed intentId,
        address indexed solver,
        string reason
    );

    modifier nonReentrant() {
        require(_status != ENTERED, "Reentrant call");
        _status = ENTERED;
        _;
        _status = NOT_ENTERED;
    }

    /**
     * @notice Constructor
     * @param _intentGateway Address of IntentGateway contract
     * @param _auctionManager Address of AuctionManager contract
     * @dev Initializes contract references and reentrancy guard
     */
    constructor(address _intentGateway, address _auctionManager) {
        require(_intentGateway != address(0), "Invalid gateway");
        require(_auctionManager != address(0), "Invalid auction manager");
        
        intentGateway = IntentGateway(_intentGateway);
        auctionManager = AuctionManager(_auctionManager);
        _status = NOT_ENTERED;
    }

    /**
     * @notice Execute an intent
     * @param intentId The intent ID to execute
     * @param callData The encoded execution call data
     */
    function execute(
        bytes32 intentId,
        bytes[] memory callData
    ) external nonReentrant {
        // Get intent
        IIntent.Intent memory intent = intentGateway.getIntent(intentId);
        require(intent.intentId != bytes32(0), "Intent not found");
        require(intent.deadline > block.timestamp, "Intent expired");

        // Get auction winner
        (address winner, uint256 fee) = auctionManager.getWinner(intentId);
        require(winner != address(0), "No winner");
        require(msg.sender == winner, "Not auction winner");

        // Update intent status
        intentGateway.updateIntentStatus(intentId, IIntent.IntentStatus.Executing);

        // Execute
        uint256 gasStart = gasleft();
        bool success = _executeCallData(intent, callData);
        uint256 gasUsed = gasStart - gasleft();

        // Store execution record
        executions[intentId] = Execution({
            intentId: intentId,
            solver: msg.sender,
            executedAt: block.timestamp,
            success: success,
            gasUsed: gasUsed
        });

        if (success) {
            intentGateway.updateIntentStatus(intentId, IIntent.IntentStatus.Completed);
            emit IntentExecuted(intentId, msg.sender, true, gasUsed);
        } else {
            intentGateway.updateIntentStatus(intentId, IIntent.IntentStatus.Failed);
            emit IntentExecuted(intentId, msg.sender, false, gasUsed);
        }
    }

    /**
     * @notice Execute call data
     * @param intent The intent
     * @param callData The call data array
     * @return success Whether execution succeeded
     */
    function _executeCallData(
        IIntent.Intent memory intent,
        bytes[] memory callData
    ) internal returns (bool success) {
        success = true;
        
        for (uint256 i = 0; i < callData.length; i++) {
            (address target, bytes memory data) = abi.decode(callData[i], (address, bytes));
            
            // Basic validation
            require(target != address(0), "Invalid target");
            require(target != address(this), "Cannot call self");
            
            // Execute call
            (bool callSuccess, ) = target.call(data);
            
            if (!callSuccess) {
                success = false;
                emit ExecutionFailed(intent.intentId, msg.sender, "Call failed");
                break;
            }
        }
        
        return success;
    }

    /**
     * @notice Simulate execution (view function)
     * @param intentId The intent ID
     * @param callData The call data
     * @return success Whether simulation succeeded
     */
    function simulateExecution(
        bytes32 intentId,
        bytes[] memory callData
    ) external view returns (bool success) {
        IIntent.Intent memory intent = intentGateway.getIntent(intentId);
        require(intent.intentId != bytes32(0), "Intent not found");
        
        // This is a simplified simulation
        // In production, you'd use more sophisticated simulation
        success = callData.length > 0;
        
        return success;
    }

    /**
     * @notice Get execution details
     * @param intentId The intent ID
     * @return The execution record
     */
    function getExecution(bytes32 intentId) external view returns (Execution memory) {
        return executions[intentId];
    }

    /**
     * @notice Check if intent has been executed
     * @param intentId The intent ID
     * @return Whether the intent has been executed
     */
    function isExecuted(bytes32 intentId) external view returns (bool) {
        return executions[intentId].executedAt > 0;
    }
}

