// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ISolver} from "../interfaces/ISolver.sol";

/**
 * @title ReputationRegistry
 * @notice Tracks and manages solver reputation scores
 * @dev Maintains execution history and performance metrics
 */
contract ReputationRegistry is ISolver {
    // Reputation storage
    mapping(address => SolverReputation) public reputations;
    
    // Authorized updaters
    mapping(address => bool) public authorizedUpdaters;
    
    // Admin
    address public admin;

    // Constants
    uint256 public constant BASIS_POINTS = 10000;
    uint256 public constant MIN_EXECUTIONS_FOR_RATING = 5;

    // Events
    event ReputationUpdated(
        address indexed solver,
        uint256 totalExecutions,
        uint256 successRate
    );
    
    event SolverActivated(address indexed solver);
    event SolverDeactivated(address indexed solver);
    event UpdaterAuthorized(address indexed updater);
    event UpdaterRevoked(address indexed updater);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    modifier onlyAuthorized() {
        require(authorizedUpdaters[msg.sender], "Not authorized");
        _;
    }

    /**
     * @notice Constructor
     * @dev Initializes the contract with admin
     */
    constructor() {
        admin = msg.sender;
    }

    /**
     * @notice Register a new solver
     * @param solver The solver address
     * @param initialStake The initial stake amount
     */
    function registerSolver(address solver, uint256 initialStake) external onlyAuthorized {
        require(solver != address(0), "Invalid solver");
        require(!reputations[solver].isActive, "Already registered");

        SolverReputation storage rep = reputations[solver];
        rep.stakeAmount = initialStake;
        rep.isActive = true;

        emit SolverActivated(solver);
    }

    /**
     * @notice Update reputation after execution
     * @param solver The solver address
     * @param success Whether execution was successful
     * @param gasUsed Gas used in execution
     * @param slippage Slippage in basis points
     */
    function updateReputation(
        address solver,
        bool success,
        uint256 gasUsed,
        uint256 slippage
    ) external onlyAuthorized {
        SolverReputation storage rep = reputations[solver];
        require(rep.isActive, "Solver not active");

        rep.totalExecutions++;
        
        if (success) {
            rep.successfulExecutions++;
            rep.totalGasSaved += gasUsed; // Simplified metric
        } else {
            rep.failedExecutions++;
        }

        // Update average slippage (weighted average)
        if (rep.totalExecutions == 1) {
            rep.averageSlippage = slippage;
        } else {
            rep.averageSlippage = 
                (rep.averageSlippage * (rep.totalExecutions - 1) + slippage) / 
                rep.totalExecutions;
        }

        emit ReputationUpdated(
            solver,
            rep.totalExecutions,
            getSuccessRate(solver)
        );
    }

    /**
     * @notice Update solver stake
     * @param solver The solver address
     * @param newStake The new stake amount
     */
    function updateStake(address solver, uint256 newStake) external onlyAuthorized {
        reputations[solver].stakeAmount = newStake;
    }

    /**
     * @notice Deactivate a solver
     * @param solver The solver address
     */
    function deactivateSolver(address solver) external onlyAuthorized {
        require(reputations[solver].isActive, "Not active");
        reputations[solver].isActive = false;
        emit SolverDeactivated(solver);
    }

    /**
     * @notice Activate a solver
     * @param solver The solver address
     */
    function activateSolver(address solver) external onlyAuthorized {
        require(!reputations[solver].isActive, "Already active");
        reputations[solver].isActive = true;
        emit SolverActivated(solver);
    }

    /**
     * @notice Get solver reputation
     * @param solver The solver address
     * @return The reputation data
     */
    function getReputation(address solver) external view returns (SolverReputation memory) {
        return reputations[solver];
    }

    /**
     * @notice Calculate success rate
     * @param solver The solver address
     * @return Success rate in basis points
     */
    function getSuccessRate(address solver) public view returns (uint256) {
        SolverReputation memory rep = reputations[solver];
        if (rep.totalExecutions == 0) return 0;
        
        return (rep.successfulExecutions * BASIS_POINTS) / rep.totalExecutions;
    }

    /**
     * @notice Check if solver is reliable
     * @param solver The solver address
     * @return Whether solver meets reliability criteria
     */
    function isReliable(address solver) external view returns (bool) {
        SolverReputation memory rep = reputations[solver];
        
        if (!rep.isActive) return false;
        if (rep.totalExecutions < MIN_EXECUTIONS_FOR_RATING) return false;
        
        uint256 successRate = getSuccessRate(solver);
        return successRate >= 9000; // 90% success rate
    }

    /**
     * @notice Get solver score (composite metric)
     * @param solver The solver address
     * @return Score between 0-10000
     */
    function getSolverScore(address solver) external view returns (uint256) {
        SolverReputation memory rep = reputations[solver];
        
        if (!rep.isActive || rep.totalExecutions < MIN_EXECUTIONS_FOR_RATING) {
            return 0;
        }

        uint256 successRate = getSuccessRate(solver);
        
        // Simple scoring: 70% success rate, 30% slippage
        uint256 slippageScore = rep.averageSlippage > BASIS_POINTS 
            ? 0 
            : BASIS_POINTS - rep.averageSlippage;
            
        return (successRate * 70 + slippageScore * 30) / 100;
    }

    /**
     * @notice Authorize an updater
     * @param updater The updater address
     */
    function authorizeUpdater(address updater) external onlyAdmin {
        require(updater != address(0), "Invalid updater");
        authorizedUpdaters[updater] = true;
        emit UpdaterAuthorized(updater);
    }

    /**
     * @notice Revoke updater authorization
     * @param updater The updater address
     */
    function revokeUpdater(address updater) external onlyAdmin {
        authorizedUpdaters[updater] = false;
        emit UpdaterRevoked(updater);
    }

    /**
     * @notice Transfer admin rights
     * @param newAdmin The new admin address
     */
    function transferAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "Invalid address");
        admin = newAdmin;
    }
}

