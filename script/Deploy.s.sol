// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {IntentGateway} from "../src/core/IntentGateway.sol";
import {AuctionManager} from "../src/core/AuctionManager.sol";
import {ExecutionRouter} from "../src/core/ExecutionRouter.sol";
import {ReputationRegistry} from "../src/core/ReputationRegistry.sol";
import {SolverStaking} from "../src/core/SolverStaking.sol";
import {SettlementModule} from "../src/core/SettlementModule.sol";

/**
 * @title Deploy
 * @notice Deployment script for NovaIntent protocol
 * @dev Run with: forge script script/Deploy.s.sol --rpc-url <RPC_URL> --broadcast
 */
contract Deploy is Script {
    IntentGateway public intentGateway;
    AuctionManager public auctionManager;
    ExecutionRouter public executionRouter;
    ReputationRegistry public reputationRegistry;
    SolverStaking public solverStaking;
    SettlementModule public settlementModule;

    address public treasury;

    function setUp() public {
        // Set treasury address (should be configured via environment)
        treasury = vm.envOr("TREASURY_ADDRESS", address(0x1234567890123456789012345678901234567890));
    }

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);

        console2.log("Deploying NovaIntent Protocol...");
        console2.log("Deployer:", vm.addr(deployerPrivateKey));
        console2.log("Treasury:", treasury);

        // Deploy IntentGateway
        console2.log("\n1. Deploying IntentGateway...");
        intentGateway = new IntentGateway();
        console2.log("IntentGateway deployed at:", address(intentGateway));

        // Deploy AuctionManager
        console2.log("\n2. Deploying AuctionManager...");
        auctionManager = new AuctionManager(address(intentGateway));
        console2.log("AuctionManager deployed at:", address(auctionManager));

        // Deploy ExecutionRouter
        console2.log("\n3. Deploying ExecutionRouter...");
        executionRouter = new ExecutionRouter(
            address(intentGateway),
            address(auctionManager)
        );
        console2.log("ExecutionRouter deployed at:", address(executionRouter));

        // Deploy ReputationRegistry
        console2.log("\n4. Deploying ReputationRegistry...");
        reputationRegistry = new ReputationRegistry();
        console2.log("ReputationRegistry deployed at:", address(reputationRegistry));

        // Deploy SolverStaking
        console2.log("\n5. Deploying SolverStaking...");
        solverStaking = new SolverStaking(treasury);
        console2.log("SolverStaking deployed at:", address(solverStaking));

        // Deploy SettlementModule
        console2.log("\n6. Deploying SettlementModule...");
        settlementModule = new SettlementModule(
            address(intentGateway),
            address(auctionManager),
            address(executionRouter),
            address(reputationRegistry),
            treasury
        );
        console2.log("SettlementModule deployed at:", address(settlementModule));

        // Setup connections
        console2.log("\n7. Setting up connections...");
        intentGateway.setAuctionManager(address(auctionManager));
        intentGateway.setExecutionRouter(address(executionRouter));
        console2.log("IntentGateway configured");

        // Authorize components
        reputationRegistry.authorizeUpdater(address(settlementModule));
        reputationRegistry.authorizeUpdater(address(executionRouter));
        console2.log("ReputationRegistry updaters authorized");

        solverStaking.authorizeSlasher(address(settlementModule));
        console2.log("SolverStaking slasher authorized");

        vm.stopBroadcast();

        // Log summary
        console2.log("\n========================================");
        console2.log("Deployment Summary");
        console2.log("========================================");
        console2.log("IntentGateway:      ", address(intentGateway));
        console2.log("AuctionManager:     ", address(auctionManager));
        console2.log("ExecutionRouter:    ", address(executionRouter));
        console2.log("ReputationRegistry: ", address(reputationRegistry));
        console2.log("SolverStaking:      ", address(solverStaking));
        console2.log("SettlementModule:   ", address(settlementModule));
        console2.log("========================================");
    }
}

