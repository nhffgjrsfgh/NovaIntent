# NovaIntent API Documentation

## Table of Contents
- [IntentGateway](#intentgateway)
- [AuctionManager](#auctionmanager)
- [ExecutionRouter](#executionrouter)
- [ReputationRegistry](#reputationregistry)
- [SolverStaking](#solverstaking)
- [SettlementModule](#settlementmodule)

---

## IntentGateway

Main entry point for user intents.

### State Variables

```solidity
string public constant NAME = "NovaIntent";
string public constant VERSION = "1.0.0";
bytes32 public immutable DOMAIN_SEPARATOR;
mapping(bytes32 => Intent) public intents;
mapping(address => uint256) public userNonces;
address public auctionManager;
address public executionRouter;
address public admin;
```

### Structs

#### Intent
```solidity
struct Intent {
    bytes32 intentId;
    address user;
    uint256 nonce;
    uint256 deadline;
    bytes targetData;
    address[] allowedSolvers;
    uint256 maxFee;
    IntentStatus status;
    uint256 createdAt;
}
```

#### IntentStatus
```solidity
enum IntentStatus {
    Pending,
    Auctioning,
    Executing,
    Completed,
    Cancelled,
    Failed
}
```

### Functions

#### submitIntent
```solidity
function submitIntent(
    Intent memory intent,
    bytes memory signature
) external returns (bytes32)
```
Submit a new intent with EIP-712 signature.

**Parameters:**
- `intent`: Intent data structure
- `signature`: User's EIP-712 signature

**Returns:**
- `bytes32`: Intent ID

**Requirements:**
- Valid user address
- Future deadline
- Positive max fee
- Correct nonce
- Valid signature

#### cancelIntent
```solidity
function cancelIntent(bytes32 intentId) external
```
Cancel a pending or auctioning intent.

**Parameters:**
- `intentId`: Intent to cancel

**Requirements:**
- Caller must be intent owner
- Status must be Pending or Auctioning

#### getIntent
```solidity
function getIntent(bytes32 intentId) external view returns (Intent memory)
```
Retrieve intent details.

**Parameters:**
- `intentId`: Intent ID

**Returns:**
- `Intent`: Complete intent data

---

## AuctionManager

Manages solver auctions with commit-reveal mechanism.

### Constants

```solidity
uint256 public constant COMMIT_PHASE_DURATION = 5 minutes;
uint256 public constant REVEAL_PHASE_DURATION = 3 minutes;
```

### Structs

#### Auction
```solidity
struct Auction {
    uint256 commitPhaseEnd;
    uint256 revealPhaseEnd;
    address[] bidders;
    address winner;
    uint256 winningFee;
    bool finalized;
}
```

#### Bid
```solidity
struct Bid {
    address solver;
    bytes32 commitmentHash;
    uint256 proposedFee;
    uint256 gasEstimate;
    uint256 timestamp;
    bool revealed;
}
```

### Functions

#### startAuction
```solidity
function startAuction(bytes32 intentId) external
```
Start an auction for a pending intent.

**Parameters:**
- `intentId`: Intent to auction

**Requirements:**
- Intent status must be Pending
- Intent not expired
- Auction not already started

#### commitBid
```solidity
function commitBid(bytes32 intentId, bytes32 commitmentHash) external
```
Submit a bid commitment (phase 1).

**Parameters:**
- `intentId`: Intent ID
- `commitmentHash`: keccak256(solver, proposedFee, gasEstimate, salt)

**Requirements:**
- Auction started
- Within commit phase
- No previous commitment from solver

#### revealBid
```solidity
function revealBid(
    bytes32 intentId,
    uint256 proposedFee,
    uint256 gasEstimate,
    bytes32 salt
) external
```
Reveal a committed bid (phase 2).

**Parameters:**
- `intentId`: Intent ID
- `proposedFee`: Proposed execution fee
- `gasEstimate`: Estimated gas cost
- `salt`: Random salt from commitment

**Requirements:**
- Commit phase ended
- Within reveal phase
- Valid commitment exists
- Matches committed hash

#### finalizeAuction
```solidity
function finalizeAuction(bytes32 intentId) external
```
Finalize auction and select winner.

**Parameters:**
- `intentId`: Intent ID

**Requirements:**
- Reveal phase ended
- Not already finalized
- At least one valid bid

#### getWinner
```solidity
function getWinner(bytes32 intentId) external view 
    returns (address winner, uint256 fee)
```
Get auction winner and winning fee.

**Parameters:**
- `intentId`: Intent ID

**Returns:**
- `winner`: Winning solver address
- `fee`: Winning bid amount

---

## ExecutionRouter

Routes and executes intents through winning solvers.

### Structs

#### Execution
```solidity
struct Execution {
    bytes32 intentId;
    address solver;
    uint256 executedAt;
    bool success;
    uint256 gasUsed;
}
```

### Functions

#### execute
```solidity
function execute(
    bytes32 intentId,
    bytes[] memory callData
) external nonReentrant
```
Execute an intent.

**Parameters:**
- `intentId`: Intent to execute
- `callData`: Array of encoded (target, data) tuples

**Requirements:**
- Intent exists and not expired
- Caller is auction winner
- Reentrancy protected

#### simulateExecution
```solidity
function simulateExecution(
    bytes32 intentId,
    bytes[] memory callData
) external view returns (bool success)
```
Simulate execution without state changes.

**Parameters:**
- `intentId`: Intent ID
- `callData`: Execution call data

**Returns:**
- `success`: Simulation result

#### getExecution
```solidity
function getExecution(bytes32 intentId) external view 
    returns (Execution memory)
```
Get execution details.

**Parameters:**
- `intentId`: Intent ID

**Returns:**
- `Execution`: Execution record

---

## ReputationRegistry

Tracks and manages solver reputation.

### Constants

```solidity
uint256 public constant BASIS_POINTS = 10000;
uint256 public constant MIN_EXECUTIONS_FOR_RATING = 5;
```

### Structs

#### SolverReputation
```solidity
struct SolverReputation {
    uint256 totalExecutions;
    uint256 successfulExecutions;
    uint256 failedExecutions;
    uint256 totalGasSaved;
    uint256 averageSlippage;
    uint256 stakeAmount;
    bool isActive;
}
```

### Functions

#### registerSolver
```solidity
function registerSolver(address solver, uint256 initialStake) external
```
Register a new solver.

**Parameters:**
- `solver`: Solver address
- `initialStake`: Initial stake amount

**Requirements:**
- Caller authorized
- Solver not already registered

#### updateReputation
```solidity
function updateReputation(
    address solver,
    bool success,
    uint256 gasUsed,
    uint256 slippage
) external
```
Update solver reputation after execution.

**Parameters:**
- `solver`: Solver address
- `success`: Execution success
- `gasUsed`: Gas consumed
- `slippage`: Slippage in basis points

**Requirements:**
- Caller authorized
- Solver active

#### getSuccessRate
```solidity
function getSuccessRate(address solver) public view 
    returns (uint256)
```
Calculate solver success rate.

**Parameters:**
- `solver`: Solver address

**Returns:**
- `uint256`: Success rate in basis points

#### getSolverScore
```solidity
function getSolverScore(address solver) external view 
    returns (uint256)
```
Get composite solver score.

**Parameters:**
- `solver`: Solver address

**Returns:**
- `uint256`: Score (0-10000)

#### isReliable
```solidity
function isReliable(address solver) external view 
    returns (bool)
```
Check if solver meets reliability criteria.

**Parameters:**
- `solver`: Solver address

**Returns:**
- `bool`: Reliability status

---

## SolverStaking

Manages solver stakes and slashing.

### Constants

```solidity
uint256 public constant MIN_STAKE = 1 ether;
uint256 public constant SLASH_PERCENTAGE = 1000; // 10%
uint256 public constant UNSTAKE_DELAY = 7 days;
```

### Structs

#### Stake
```solidity
struct Stake {
    uint256 amount;
    uint256 stakedAt;
    uint256 unstakeRequestedAt;
    bool isStaked;
}
```

### Functions

#### stake
```solidity
function stake() external payable
```
Stake ETH to become a solver.

**Requirements:**
- Value >= MIN_STAKE
- Not already staked

#### addStake
```solidity
function addStake() external payable
```
Add more stake to existing position.

**Requirements:**
- Already staked
- Non-zero value

#### requestUnstake
```solidity
function requestUnstake() external
```
Request to unstake (starts 7-day delay).

**Requirements:**
- Currently staked
- No pending request

#### withdraw
```solidity
function withdraw() external
```
Withdraw stake after delay period.

**Requirements:**
- Unstake requested
- Delay period passed

#### slash
```solidity
function slash(address solver, string calldata reason) external
```
Slash a solver's stake.

**Parameters:**
- `solver`: Solver to slash
- `reason`: Reason for slashing

**Requirements:**
- Caller authorized
- Solver has stake

---

## SettlementModule

Handles payments and final settlement.

### Constants

```solidity
uint256 public constant PROTOCOL_FEE_BPS = 50; // 0.5%
uint256 public constant BONUS_THRESHOLD_BPS = 500; // 5%
```

### Structs

#### Settlement
```solidity
struct Settlement {
    bytes32 intentId;
    address solver;
    uint256 feeAmount;
    uint256 protocolFee;
    uint256 solverReward;
    uint256 settledAt;
    bool settled;
}
```

### Functions

#### settle
```solidity
function settle(bytes32 intentId) external payable
```
Settle a completed intent.

**Parameters:**
- `intentId`: Intent to settle

**Requirements:**
- Not already settled
- Intent completed successfully
- Sufficient payment (msg.value >= fee)

**Actions:**
- Distributes fees
- Updates reputation
- Pays solver
- Refunds excess

#### settleFailed
```solidity
function settleFailed(bytes32 intentId) external
```
Settle a failed intent.

**Parameters:**
- `intentId`: Intent ID

**Requirements:**
- Not already settled
- Intent status Failed

**Actions:**
- Records zero-payment settlement
- Updates reputation negatively

#### getSettlement
```solidity
function getSettlement(bytes32 intentId) external view 
    returns (Settlement memory)
```
Get settlement details.

**Parameters:**
- `intentId`: Intent ID

**Returns:**
- `Settlement`: Settlement record

---

## Events

### IntentGateway Events

```solidity
event IntentSubmitted(
    bytes32 indexed intentId,
    address indexed user,
    uint256 deadline,
    uint256 maxFee
);

event IntentCancelled(bytes32 indexed intentId, address indexed user);

event IntentStatusUpdated(
    bytes32 indexed intentId,
    IntentStatus oldStatus,
    IntentStatus newStatus
);
```

### AuctionManager Events

```solidity
event AuctionStarted(bytes32 indexed intentId, uint256 commitPhaseEnd, uint256 revealPhaseEnd);
event BidCommitted(bytes32 indexed intentId, address indexed solver, bytes32 commitmentHash);
event BidRevealed(bytes32 indexed intentId, address indexed solver, uint256 proposedFee, uint256 gasEstimate);
event SolverSelected(bytes32 indexed intentId, address indexed solver, uint256 fee);
```

### ExecutionRouter Events

```solidity
event IntentExecuted(bytes32 indexed intentId, address indexed solver, bool success, uint256 gasUsed);
event ExecutionFailed(bytes32 indexed intentId, address indexed solver, string reason);
```

### ReputationRegistry Events

```solidity
event ReputationUpdated(address indexed solver, uint256 totalExecutions, uint256 successRate);
event SolverActivated(address indexed solver);
event SolverDeactivated(address indexed solver);
```

### SolverStaking Events

```solidity
event StakeAdded(address indexed solver, uint256 amount);
event StakeWithdrawn(address indexed solver, uint256 amount);
event SolverSlashed(address indexed solver, uint256 amount, string reason);
```

### SettlementModule Events

```solidity
event Settled(bytes32 indexed intentId, address indexed solver, uint256 solverReward, uint256 protocolFee);
```

---

## Error Codes

Common revert messages:

- `"Invalid address"`: Zero address provided
- `"Only admin"`: Caller not authorized admin
- `"Not authorized"`: Caller not authorized for action
- `"Intent not found"`: Intent ID doesn't exist
- `"Intent expired"`: Past deadline
- `"Invalid signature"`: EIP-712 signature verification failed
- `"Invalid nonce"`: Nonce mismatch
- `"Already finalized"`: Action already completed
- `"Insufficient stake"`: Below minimum stake
- `"Reentrant call"`: Reentrancy detected

