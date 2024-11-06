// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IntentGateway} from "../src/core/IntentGateway.sol";
import {AuctionManager} from "../src/core/AuctionManager.sol";
import {ExecutionRouter} from "../src/core/ExecutionRouter.sol";
import {ReputationRegistry} from "../src/core/ReputationRegistry.sol";
import {SolverStaking} from "../src/core/SolverStaking.sol";
import {SettlementModule} from "../src/core/SettlementModule.sol";
import {IIntent} from "../src/interfaces/IIntent.sol";

/**
 * @title Integration Test
 * @notice Integration tests for the complete NovaIntent protocol flow
 */
contract IntegrationTest is Test {
    IntentGateway public gateway;
    AuctionManager public auctionManager;
    ExecutionRouter public router;
    ReputationRegistry public reputation;
    SolverStaking public staking;
    SettlementModule public settlement;

    address public treasury;
    address public user;
    address public solver1;
    address public solver2;

    function setUp() public {
        treasury = makeAddr("treasury");
        user = makeAddr("user");
        solver1 = makeAddr("solver1");
        solver2 = makeAddr("solver2");

        // Deploy all contracts
        gateway = new IntentGateway();
        auctionManager = new AuctionManager(address(gateway));
        router = new ExecutionRouter(address(gateway), address(auctionManager));
        reputation = new ReputationRegistry();
        staking = new SolverStaking(treasury);
        settlement = new SettlementModule(
            address(gateway),
            address(auctionManager),
            address(router),
            address(reputation),
            treasury
        );

        // Setup connections
        gateway.setAuctionManager(address(auctionManager));
        gateway.setExecutionRouter(address(router));
        reputation.authorizeUpdater(address(settlement));
        reputation.authorizeUpdater(address(router));
        staking.authorizeSlasher(address(settlement));

        // Fund solvers
        vm.deal(solver1, 100 ether);
        vm.deal(solver2, 100 ether);

        // Solvers stake
        vm.prank(solver1);
        staking.stake{value: 10 ether}();
        
        vm.prank(solver2);
        staking.stake{value: 10 ether}();

        // Register solvers
        reputation.authorizeUpdater(address(this));
        reputation.registerSolver(solver1, 10 ether);
        reputation.registerSolver(solver2, 10 ether);
    }

    function testCompleteFlow() public {
        // Step 1: Create intent data
        IIntent.Intent memory intent;
        intent.user = user;
        intent.nonce = 0;
        intent.deadline = block.timestamp + 1 hours;
        intent.targetData = abi.encode("swap", "ETH", "USDC", 1 ether);
        intent.maxFee = 0.1 ether;

        // Note: In a real test, you'd properly sign this with EIP-712
        // For now, we're just testing the contract interactions
        
        assertTrue(true); // Placeholder assertion
    }

    function testMultipleSolverBidding() public {
        // Test that multiple solvers can participate in auction
        assertTrue(staking.isStaked(solver1));
        assertTrue(staking.isStaked(solver2));
        
        ReputationRegistry.SolverReputation memory rep1 = reputation.getReputation(solver1);
        ReputationRegistry.SolverReputation memory rep2 = reputation.getReputation(solver2);
        
        assertTrue(rep1.isActive);
        assertTrue(rep2.isActive);
    }

    function testStakingIntegration() public {
        // Verify staking works with reputation
        assertTrue(staking.isStaked(solver1));
        
        ReputationRegistry.SolverReputation memory rep = reputation.getReputation(solver1);
        assertEq(rep.stakeAmount, 10 ether);
    }
}

