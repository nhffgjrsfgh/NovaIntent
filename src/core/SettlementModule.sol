// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IIntent} from "../interfaces/IIntent.sol";
import {IntentGateway} from "./IntentGateway.sol";
import {AuctionManager} from "./AuctionManager.sol";
import {ExecutionRouter} from "./ExecutionRouter.sol";
import {ReputationRegistry} from "./ReputationRegistry.sol";

/**
 * @title SettlementModule
 * @notice Handles final settlement and solver rewards
 * @dev Coordinates payment distribution and reputation updates
 */
contract SettlementModule {
    // Contract references
    IntentGateway public immutable intentGateway;
    AuctionManager public immutable auctionManager;
    ExecutionRouter public immutable executionRouter;
    ReputationRegistry public immutable reputationRegistry;

    // Settlement parameters
    uint256 public constant PROTOCOL_FEE_BPS = 50; // 0.5%
    uint256 public constant BASIS_POINTS = 10000;
    uint256 public constant BONUS_THRESHOLD_BPS = 500; // 5% better than expected

    // Settlement tracking
    struct Settlement {
        bytes32 intentId;
        address solver;
        uint256 feeAmount;
        uint256 protocolFee;
        uint256 solverReward;
        uint256 settledAt;
        bool settled;
    }

    mapping(bytes32 => Settlement) public settlements;

    // Protocol treasury
    address public treasury;
    uint256 public protocolFeesCollected;

    // Admin
    address public admin;

    // Events
    event Settled(
        bytes32 indexed intentId,
        address indexed solver,
        uint256 solverReward,
        uint256 protocolFee
    );

    event ProtocolFeesWithdrawn(address indexed to, uint256 amount);
    event TreasuryUpdated(address indexed newTreasury);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    /**
     * @notice Constructor
     * @param _intentGateway IntentGateway address
     * @param _auctionManager AuctionManager address
     * @param _executionRouter ExecutionRouter address
     * @param _reputationRegistry ReputationRegistry address
     * @param _treasury Treasury address
     */
    constructor(
        address _intentGateway,
        address _auctionManager,
        address _executionRouter,
        address _reputationRegistry,
        address _treasury
    ) {
        require(_intentGateway != address(0), "Invalid gateway");
        require(_auctionManager != address(0), "Invalid auction manager");
        require(_executionRouter != address(0), "Invalid execution router");
        require(_reputationRegistry != address(0), "Invalid reputation registry");
        require(_treasury != address(0), "Invalid treasury");

        intentGateway = IntentGateway(_intentGateway);
        auctionManager = AuctionManager(_auctionManager);
        executionRouter = ExecutionRouter(_executionRouter);
        reputationRegistry = ReputationRegistry(_reputationRegistry);
        treasury = _treasury;
        admin = msg.sender;
    }

    /**
     * @notice Settle an executed intent
     * @param intentId The intent ID to settle
     */
    function settle(bytes32 intentId) external payable {
        require(!settlements[intentId].settled, "Already settled");

        // Get intent and execution data
        IIntent.Intent memory intent = intentGateway.getIntent(intentId);
        require(intent.status == IIntent.IntentStatus.Completed, "Intent not completed");

        ExecutionRouter.Execution memory execution = executionRouter.getExecution(intentId);
        require(execution.success, "Execution not successful");

        (address winner, uint256 fee) = auctionManager.getWinner(intentId);
        require(winner != address(0), "No winner");
        require(msg.value >= fee, "Insufficient payment");

        // Calculate fees
        uint256 protocolFee = (fee * PROTOCOL_FEE_BPS) / BASIS_POINTS;
        uint256 solverReward = fee - protocolFee;

        // Check for bonus eligibility (simplified)
        if (_shouldReceiveBonus(execution)) {
            uint256 bonus = (solverReward * BONUS_THRESHOLD_BPS) / BASIS_POINTS;
            solverReward += bonus;
        }

        // Store settlement
        settlements[intentId] = Settlement({
            intentId: intentId,
            solver: winner,
            feeAmount: fee,
            protocolFee: protocolFee,
            solverReward: solverReward,
            settledAt: block.timestamp,
            settled: true
        });

        // Update protocol fees
        protocolFeesCollected += protocolFee;

        // Transfer solver reward
        (bool success, ) = winner.call{value: solverReward}("");
        require(success, "Solver payment failed");

        // Update reputation
        reputationRegistry.updateReputation(
            winner,
            true,
            execution.gasUsed,
            _calculateSlippage(intent, execution)
        );

        // Refund excess payment
        if (msg.value > fee) {
            (bool refundSuccess, ) = msg.sender.call{value: msg.value - fee}("");
            require(refundSuccess, "Refund failed");
        }

        emit Settled(intentId, winner, solverReward, protocolFee);
    }

    /**
     * @notice Settle a failed intent
     * @param intentId The intent ID
     */
    function settleFailed(bytes32 intentId) external {
        require(!settlements[intentId].settled, "Already settled");

        IIntent.Intent memory intent = intentGateway.getIntent(intentId);
        require(intent.status == IIntent.IntentStatus.Failed, "Intent not failed");

        ExecutionRouter.Execution memory execution = executionRouter.getExecution(intentId);
        require(!execution.success, "Execution was successful");

        // Mark as settled with no payment
        settlements[intentId] = Settlement({
            intentId: intentId,
            solver: execution.solver,
            feeAmount: 0,
            protocolFee: 0,
            solverReward: 0,
            settledAt: block.timestamp,
            settled: true
        });

        // Update reputation negatively
        reputationRegistry.updateReputation(
            execution.solver,
            false,
            execution.gasUsed,
            BASIS_POINTS // Maximum slippage for failed execution
        );

        emit Settled(intentId, execution.solver, 0, 0);
    }

    /**
     * @notice Check if solver should receive bonus
     * @param execution The execution data
     * @return Whether bonus should be applied
     */
    function _shouldReceiveBonus(
        ExecutionRouter.Execution memory execution
    ) internal pure returns (bool) {
        // Simplified bonus logic
        // In production, compare actual vs expected gas, slippage, etc.
        return execution.gasUsed < 500000; // Example threshold
    }

    /**
     * @notice Calculate slippage
     * @param intent The intent
     * @param execution The execution
     * @return Slippage in basis points
     */
    function _calculateSlippage(
        IIntent.Intent memory intent,
        ExecutionRouter.Execution memory execution
    ) internal pure returns (uint256) {
        // Simplified slippage calculation
        // In production, this would compare expected vs actual output
        return execution.success ? 50 : BASIS_POINTS; // 0.5% or 100%
    }

    /**
     * @notice Get settlement details
     * @param intentId The intent ID
     * @return The settlement data
     */
    function getSettlement(bytes32 intentId) external view returns (Settlement memory) {
        return settlements[intentId];
    }

    /**
     * @notice Check if intent is settled
     * @param intentId The intent ID
     * @return Whether the intent is settled
     */
    function isSettled(bytes32 intentId) external view returns (bool) {
        return settlements[intentId].settled;
    }

    /**
     * @notice Withdraw protocol fees
     * @param amount The amount to withdraw
     */
    function withdrawProtocolFees(uint256 amount) external onlyAdmin {
        require(amount <= protocolFeesCollected, "Insufficient fees");
        require(address(this).balance >= amount, "Insufficient balance");

        protocolFeesCollected -= amount;

        (bool success, ) = treasury.call{value: amount}("");
        require(success, "Transfer failed");

        emit ProtocolFeesWithdrawn(treasury, amount);
    }

    /**
     * @notice Update treasury address
     * @param newTreasury The new treasury address
     */
    function updateTreasury(address newTreasury) external onlyAdmin {
        require(newTreasury != address(0), "Invalid treasury");
        treasury = newTreasury;
        emit TreasuryUpdated(newTreasury);
    }

    /**
     * @notice Transfer admin rights
     * @param newAdmin The new admin address
     */
    function transferAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "Invalid address");
        admin = newAdmin;
    }

    /**
     * @notice Receive ETH
     */
    receive() external payable {}
}

