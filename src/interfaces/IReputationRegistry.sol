// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ISolver} from "./ISolver.sol";

/**
 * @title IReputationRegistry
 * @notice Interface for the Reputation Registry
 */
interface IReputationRegistry {
    /**
     * @notice Register a new solver
     * @param solver The solver address
     * @param initialStake The initial stake amount
     */
    function registerSolver(address solver, uint256 initialStake) external;

    /**
     * @notice Update solver reputation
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
    ) external;

    /**
     * @notice Get solver reputation
     * @param solver The solver address
     * @return The reputation data
     */
    function getReputation(address solver) 
        external 
        view 
        returns (ISolver.SolverReputation memory);

    /**
     * @notice Calculate success rate
     * @param solver The solver address
     * @return Success rate in basis points
     */
    function getSuccessRate(address solver) external view returns (uint256);

    /**
     * @notice Check if solver is reliable
     * @param solver The solver address
     * @return Whether solver meets reliability criteria
     */
    function isReliable(address solver) external view returns (bool);

    /**
     * @notice Get solver score
     * @param solver The solver address
     * @return Score between 0-10000
     */
    function getSolverScore(address solver) external view returns (uint256);
}

