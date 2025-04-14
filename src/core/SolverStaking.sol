// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title SolverStaking
 * @notice Manages solver stakes and slashing mechanism
 * @dev Implements bonding and slashing for solver accountability
 */
contract SolverStaking {
    // Staking parameters
    uint256 public constant MIN_STAKE = 1 ether;
    uint256 public constant SLASH_PERCENTAGE = 1000; // 10% in basis points
    uint256 public constant BASIS_POINTS = 10000;
    uint256 public constant UNSTAKE_DELAY = 7 days;

    // Stake tracking
    struct Stake {
        uint256 amount;
        uint256 stakedAt;
        uint256 unstakeRequestedAt;
        bool isStaked;
    }

    mapping(address => Stake) public stakes;
    
    // Slashing records
    struct SlashRecord {
        address solver;
        uint256 amount;
        uint256 timestamp;
        string reason;
    }

    SlashRecord[] public slashHistory;
    mapping(address => uint256) public totalSlashed;

    // Admin and authorized slashers
    address public admin;
    mapping(address => bool) public authorizedSlashers;

    // Treasury for slashed funds
    address public treasury;

    // Events
    event StakeAdded(address indexed solver, uint256 amount);
    event StakeWithdrawn(address indexed solver, uint256 amount);
    event UnstakeRequested(address indexed solver, uint256 requestTime);
    event SolverSlashed(address indexed solver, uint256 amount, string reason);
    event SlasherAuthorized(address indexed slasher);
    event SlasherRevoked(address indexed slasher);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    modifier onlyAuthorizedSlasher() {
        require(authorizedSlashers[msg.sender], "Not authorized");
        _;
    }

    /**
     * @notice Constructor
     * @param _treasury Treasury address for slashed funds
     * @dev Initializes admin and treasury address
     */
    constructor(address _treasury) {
        require(_treasury != address(0), "Invalid treasury");
        admin = msg.sender;
        treasury = _treasury;
    }

    /**
     * @notice Stake ETH to become a solver
     */
    function stake() external payable {
        require(msg.value >= MIN_STAKE, "Insufficient stake");
        require(!stakes[msg.sender].isStaked, "Already staked");

        stakes[msg.sender] = Stake({
            amount: msg.value,
            stakedAt: block.timestamp,
            unstakeRequestedAt: 0,
            isStaked: true
        });

        emit StakeAdded(msg.sender, msg.value);
    }

    /**
     * @notice Add more stake
     */
    function addStake() external payable {
        require(stakes[msg.sender].isStaked, "Not staked");
        require(msg.value > 0, "Zero amount");

        stakes[msg.sender].amount += msg.value;
        
        // Cancel unstake request if exists
        if (stakes[msg.sender].unstakeRequestedAt > 0) {
            stakes[msg.sender].unstakeRequestedAt = 0;
        }

        emit StakeAdded(msg.sender, msg.value);
    }

    /**
     * @notice Request to unstake
     */
    function requestUnstake() external {
        Stake storage solverStake = stakes[msg.sender];
        require(solverStake.isStaked, "Not staked");
        require(solverStake.unstakeRequestedAt == 0, "Already requested");

        solverStake.unstakeRequestedAt = block.timestamp;
        emit UnstakeRequested(msg.sender, block.timestamp);
    }

    /**
     * @notice Withdraw stake after delay period
     */
    function withdraw() external {
        Stake storage solverStake = stakes[msg.sender];
        require(solverStake.isStaked, "Not staked");
        require(solverStake.unstakeRequestedAt > 0, "Unstake not requested");
        require(
            block.timestamp >= solverStake.unstakeRequestedAt + UNSTAKE_DELAY,
            "Unstake delay not passed"
        );

        uint256 amount = solverStake.amount;
        require(amount > 0, "No stake to withdraw");

        // Reset stake
        delete stakes[msg.sender];

        // Transfer stake back
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");

        emit StakeWithdrawn(msg.sender, amount);
    }

    /**
     * @notice Slash a solver's stake
     * @param solver The solver to slash
     * @param reason The reason for slashing
     */
    function slash(address solver, string calldata reason) external onlyAuthorizedSlasher {
        Stake storage solverStake = stakes[solver];
        require(solverStake.isStaked, "Solver not staked");
        require(solverStake.amount > 0, "No stake to slash");

        uint256 slashAmount = (solverStake.amount * SLASH_PERCENTAGE) / BASIS_POINTS;
        slashAmount = slashAmount > solverStake.amount ? solverStake.amount : slashAmount;

        solverStake.amount -= slashAmount;
        totalSlashed[solver] += slashAmount;

        // Record slash
        slashHistory.push(SlashRecord({
            solver: solver,
            amount: slashAmount,
            timestamp: block.timestamp,
            reason: reason
        }));

        // Transfer to treasury
        (bool success, ) = treasury.call{value: slashAmount}("");
        require(success, "Transfer to treasury failed");

        emit SolverSlashed(solver, slashAmount, reason);
    }

    /**
     * @notice Get stake information
     * @param solver The solver address
     * @return The stake data
     */
    function getStake(address solver) external view returns (Stake memory) {
        return stakes[solver];
    }

    /**
     * @notice Check if solver is staked
     * @param solver The solver address
     * @return Whether solver has active stake
     */
    function isStaked(address solver) external view returns (bool) {
        return stakes[solver].isStaked && stakes[solver].amount >= MIN_STAKE;
    }

    /**
     * @notice Get slash history count
     * @return Number of slash records
     */
    function getSlashHistoryCount() external view returns (uint256) {
        return slashHistory.length;
    }

    /**
     * @notice Get slash record by index
     * @param index The record index
     * @return The slash record
     */
    function getSlashRecord(uint256 index) external view returns (SlashRecord memory) {
        require(index < slashHistory.length, "Invalid index");
        return slashHistory[index];
    }

    /**
     * @notice Authorize a slasher
     * @param slasher The slasher address
     */
    function authorizeSlasher(address slasher) external onlyAdmin {
        require(slasher != address(0), "Invalid slasher");
        authorizedSlashers[slasher] = true;
        emit SlasherAuthorized(slasher);
    }

    /**
     * @notice Revoke slasher authorization
     * @param slasher The slasher address
     */
    function revokeSlasher(address slasher) external onlyAdmin {
        authorizedSlashers[slasher] = false;
        emit SlasherRevoked(slasher);
    }

    /**
     * @notice Update treasury address
     * @param newTreasury The new treasury address
     */
    function updateTreasury(address newTreasury) external onlyAdmin {
        require(newTreasury != address(0), "Invalid treasury");
        treasury = newTreasury;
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

