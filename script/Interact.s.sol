// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {IntentGateway} from "../src/core/IntentGateway.sol";

/**
 * @title Interact
 * @notice Script for interacting with deployed contracts
 */
contract Interact is Script {
    function run() public {
        address gatewayAddress = vm.envAddress("INTENT_GATEWAY");
        
        vm.startBroadcast();

        IntentGateway gateway = IntentGateway(gatewayAddress);
        
        console2.log("IntentGateway:", address(gateway));
        console2.log("Admin:", gateway.admin());
        console2.log("AuctionManager:", gateway.auctionManager());
        console2.log("ExecutionRouter:", gateway.executionRouter());

        vm.stopBroadcast();
    }
}

