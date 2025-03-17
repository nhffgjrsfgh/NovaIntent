// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IIntent} from "../interfaces/IIntent.sol";
import {ISolver} from "../interfaces/ISolver.sol";
import {IntentGateway} from "./IntentGateway.sol";

/**
 * @title AuctionManager
 * @notice Manages solver auctions using commit-reveal mechanism
 * @dev Prevents frontrunning through two-phase bidding
 */
contract AuctionManager is ISolver {
    // Reference to IntentGateway
    IntentGateway public immutable intentGateway;

    // Auction parameters
    uint256 public constant COMMIT_PHASE_DURATION = 5 minutes;
    uint256 public constant REVEAL_PHASE_DURATION = 3 minutes;

    // Intent auction tracking
    struct Auction {
        uint256 commitPhaseEnd;
        uint256 revealPhaseEnd;
        address[] bidders;
        address winner;
        uint256 winningFee;
        bool finalized;
    }

    mapping(bytes32 => Auction) public auctions;
    mapping(bytes32 => mapping(address => Bid)) public bids;

    // Admin
    address public admin;

    // Events
    event AuctionStarted(bytes32 indexed intentId, uint256 commitPhaseEnd, uint256 revealPhaseEnd);
    event AuctionFinalized(bytes32 indexed intentId, address indexed winner, uint256 fee);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    /**
     * @notice Constructor
     * @param _intentGateway Address of IntentGateway contract
     * @dev Sets the intent gateway reference and initializes admin
     */
    constructor(address _intentGateway) {
        require(_intentGateway != address(0), "Invalid gateway address");
        intentGateway = IntentGateway(_intentGateway);
        admin = msg.sender;
    }

    /**
     * @notice Start an auction for an intent
     * @param intentId The intent ID
     */
    function startAuction(bytes32 intentId) external {
        IIntent.Intent memory intent = intentGateway.getIntent(intentId);
        require(intent.status == IIntent.IntentStatus.Pending, "Invalid intent status");
        require(intent.deadline > block.timestamp, "Intent expired");
        require(auctions[intentId].commitPhaseEnd == 0, "Auction already started");

        Auction storage auction = auctions[intentId];
        auction.commitPhaseEnd = block.timestamp + COMMIT_PHASE_DURATION;
        auction.revealPhaseEnd = auction.commitPhaseEnd + REVEAL_PHASE_DURATION;

        intentGateway.updateIntentStatus(intentId, IIntent.IntentStatus.Auctioning);

        emit AuctionStarted(intentId, auction.commitPhaseEnd, auction.revealPhaseEnd);
    }

    /**
     * @notice Commit a bid (phase 1)
     * @param intentId The intent ID
     * @param commitmentHash Hash of (solverAddress, proposedFee, gasEstimate, salt)
     */
    function commitBid(bytes32 intentId, bytes32 commitmentHash) external {
        Auction storage auction = auctions[intentId];
        require(auction.commitPhaseEnd > 0, "Auction not started");
        require(block.timestamp < auction.commitPhaseEnd, "Commit phase ended");
        require(bids[intentId][msg.sender].commitmentHash == bytes32(0), "Bid already committed");

        Bid storage bid = bids[intentId][msg.sender];
        bid.solver = msg.sender;
        bid.commitmentHash = commitmentHash;
        bid.timestamp = block.timestamp;

        auction.bidders.push(msg.sender);

        emit BidCommitted(intentId, msg.sender, commitmentHash);
    }

    /**
     * @notice Reveal a bid (phase 2)
     * @param intentId The intent ID
     * @param proposedFee The proposed execution fee
     * @param gasEstimate The estimated gas cost
     * @param salt Random salt used in commitment
     */
    function revealBid(
        bytes32 intentId,
        uint256 proposedFee,
        uint256 gasEstimate,
        bytes32 salt
    ) external {
        Auction storage auction = auctions[intentId];
        require(block.timestamp >= auction.commitPhaseEnd, "Commit phase not ended");
        require(block.timestamp < auction.revealPhaseEnd, "Reveal phase ended");

        Bid storage bid = bids[intentId][msg.sender];
        require(bid.commitmentHash != bytes32(0), "No commitment found");
        require(!bid.revealed, "Already revealed");

        // Verify commitment
        bytes32 expectedHash = keccak256(
            abi.encodePacked(msg.sender, proposedFee, gasEstimate, salt)
        );
        require(bid.commitmentHash == expectedHash, "Invalid reveal");

        // Store revealed data
        bid.proposedFee = proposedFee;
        bid.gasEstimate = gasEstimate;
        bid.revealed = true;

        emit BidRevealed(intentId, msg.sender, proposedFee, gasEstimate);
    }

    /**
     * @notice Finalize auction and select winner
     * @param intentId The intent ID
     */
    function finalizeAuction(bytes32 intentId) external {
        Auction storage auction = auctions[intentId];
        require(block.timestamp >= auction.revealPhaseEnd, "Reveal phase not ended");
        require(!auction.finalized, "Already finalized");

        IIntent.Intent memory intent = intentGateway.getIntent(intentId);
        require(intent.status == IIntent.IntentStatus.Auctioning, "Invalid intent status");

        address bestSolver = address(0);
        uint256 bestFee = type(uint256).max;

        // Find best bid
        for (uint256 i = 0; i < auction.bidders.length; i++) {
            address solver = auction.bidders[i];
            Bid storage bid = bids[intentId][solver];

            if (bid.revealed && bid.proposedFee < bestFee && bid.proposedFee <= intent.maxFee) {
                // Check if solver is whitelisted (if applicable)
                if (intent.allowedSolvers.length > 0) {
                    bool isAllowed = false;
                    for (uint256 j = 0; j < intent.allowedSolvers.length; j++) {
                        if (intent.allowedSolvers[j] == solver) {
                            isAllowed = true;
                            break;
                        }
                    }
                    if (!isAllowed) continue;
                }

                bestSolver = solver;
                bestFee = bid.proposedFee;
            }
        }

        require(bestSolver != address(0), "No valid bids");

        auction.winner = bestSolver;
        auction.winningFee = bestFee;
        auction.finalized = true;

        emit SolverSelected(intentId, bestSolver, bestFee);
        emit AuctionFinalized(intentId, bestSolver, bestFee);
    }

    /**
     * @notice Get auction details
     * @param intentId The intent ID
     * @return The auction data
     */
    function getAuction(bytes32 intentId) external view returns (Auction memory) {
        return auctions[intentId];
    }

    /**
     * @notice Get bid details
     * @param intentId The intent ID
     * @param solver The solver address
     * @return The bid data
     */
    function getBid(bytes32 intentId, address solver) external view returns (Bid memory) {
        return bids[intentId][solver];
    }

    /**
     * @notice Get auction winner
     * @param intentId The intent ID
     * @return winner The winner address
     * @return fee The winning fee
     */
    function getWinner(bytes32 intentId) external view returns (address winner, uint256 fee) {
        Auction storage auction = auctions[intentId];
        require(auction.finalized, "Auction not finalized");
        return (auction.winner, auction.winningFee);
    }
}

