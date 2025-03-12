// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IIntent} from "../interfaces/IIntent.sol";
import {IntentHashLib} from "../libraries/IntentHashLib.sol";
import {SignatureVerifier} from "../libraries/SignatureVerifier.sol";

/**
 * @title IntentGateway
 * @notice Entry point for submitting and managing user intents
 * @dev Handles intent storage, validation, and lifecycle management
 */
contract IntentGateway is IIntent {
    using IntentHashLib for Intent;

    // Contract name and version for EIP-712
    string public constant NAME = "NovaIntent";
    string public constant VERSION = "1.0.0";

    // Domain separator for EIP-712
    bytes32 public immutable DOMAIN_SEPARATOR;

    // Intent storage
    mapping(bytes32 => Intent) public intents;
    
    // User nonce tracking for replay protection
    mapping(address => uint256) public userNonces;
    
    // Authorized auction manager
    address public auctionManager;
    
    // Authorized execution router
    address public executionRouter;

    // Admin address
    address public admin;

    // Modifiers
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    modifier onlyAuctionManager() {
        require(msg.sender == auctionManager, "Only auction manager");
        _;
    }

    modifier onlyExecutionRouter() {
        require(msg.sender == executionRouter, "Only execution router");
        _;
    }

    /**
     * @notice Constructor
     * @dev Initializes the contract with admin and domain separator
     */
    constructor() {
        admin = msg.sender;
        DOMAIN_SEPARATOR = IntentHashLib.domainSeparator(
            NAME,
            VERSION,
            block.chainid,
            address(this)
        );
    }

    /**
     * @notice Submit a new intent
     * @param intent The intent to submit
     * @param signature The user's signature
     */
    function submitIntent(
        Intent memory intent,
        bytes memory signature
    ) external returns (bytes32) {
        // Validate intent
        require(intent.user != address(0), "Invalid user");
        require(intent.deadline > block.timestamp, "Intent expired");
        require(intent.maxFee > 0, "Invalid max fee");
        require(intent.nonce == userNonces[intent.user], "Invalid nonce");

        // Generate intent ID
        intent.intentId = IntentHashLib.generateIntentId(
            intent.user,
            intent.nonce,
            block.timestamp
        );

        // Verify signature
        bytes32 intentHash = IntentHashLib.typedDataHash(intent, DOMAIN_SEPARATOR);
        require(
            SignatureVerifier.verify(intentHash, signature, intent.user),
            "Invalid signature"
        );

        // Store intent
        intent.status = IntentStatus.Pending;
        intent.createdAt = block.timestamp;
        intents[intent.intentId] = intent;

        // Increment user nonce
        userNonces[intent.user]++;

        emit IntentSubmitted(
            intent.intentId,
            intent.user,
            intent.deadline,
            intent.maxFee
        );

        return intent.intentId;
    }

    /**
     * @notice Cancel an intent
     * @param intentId The intent ID to cancel
     */
    function cancelIntent(bytes32 intentId) external {
        Intent storage intent = intents[intentId];
        require(intent.user == msg.sender, "Not intent owner");
        require(
            intent.status == IntentStatus.Pending ||
            intent.status == IntentStatus.Auctioning,
            "Cannot cancel"
        );

        IntentStatus oldStatus = intent.status;
        intent.status = IntentStatus.Cancelled;

        emit IntentCancelled(intentId, msg.sender);
        emit IntentStatusUpdated(intentId, oldStatus, IntentStatus.Cancelled);
    }

    /**
     * @notice Update intent status
     * @param intentId The intent ID
     * @param newStatus The new status
     */
    function updateIntentStatus(
        bytes32 intentId,
        IntentStatus newStatus
    ) external {
        require(
            msg.sender == auctionManager || msg.sender == executionRouter,
            "Unauthorized"
        );

        Intent storage intent = intents[intentId];
        require(intent.intentId != bytes32(0), "Intent not found");

        IntentStatus oldStatus = intent.status;
        intent.status = newStatus;

        emit IntentStatusUpdated(intentId, oldStatus, newStatus);
    }

    /**
     * @notice Get intent details
     * @param intentId The intent ID
     * @return The intent
     */
    function getIntent(bytes32 intentId) external view returns (Intent memory) {
        return intents[intentId];
    }

    /**
     * @notice Set auction manager address
     * @param _auctionManager The auction manager address
     */
    function setAuctionManager(address _auctionManager) external onlyAdmin {
        require(_auctionManager != address(0), "Invalid address");
        auctionManager = _auctionManager;
    }

    /**
     * @notice Set execution router address
     * @param _executionRouter The execution router address
     */
    function setExecutionRouter(address _executionRouter) external onlyAdmin {
        require(_executionRouter != address(0), "Invalid address");
        executionRouter = _executionRouter;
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

