// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title IAuctionManager
 * @notice Interface for the Auction Manager
 */
interface IAuctionManager {
    /**
     * @notice Start an auction for an intent
     * @param intentId The intent ID
     */
    function startAuction(bytes32 intentId) external;

    /**
     * @notice Commit a bid
     * @param intentId The intent ID
     * @param commitmentHash Hash of bid data
     */
    function commitBid(bytes32 intentId, bytes32 commitmentHash) external;

    /**
     * @notice Reveal a bid
     * @param intentId The intent ID
     * @param proposedFee The proposed fee
     * @param gasEstimate The gas estimate
     * @param salt Random salt
     */
    function revealBid(
        bytes32 intentId,
        uint256 proposedFee,
        uint256 gasEstimate,
        bytes32 salt
    ) external;

    /**
     * @notice Finalize auction
     * @param intentId The intent ID
     */
    function finalizeAuction(bytes32 intentId) external;

    /**
     * @notice Get auction winner
     * @param intentId The intent ID
     * @return winner The winner address
     * @return fee The winning fee
     */
    function getWinner(bytes32 intentId) 
        external 
        view 
        returns (address winner, uint256 fee);
}

