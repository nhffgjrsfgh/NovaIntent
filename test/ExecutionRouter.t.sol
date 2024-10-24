// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IntentGateway} from "../src/core/IntentGateway.sol";
import {AuctionManager} from "../src/core/AuctionManager.sol";
import {ExecutionRouter} from "../src/core/ExecutionRouter.sol";

contract ExecutionRouterTest is Test {
    IntentGateway public gateway;
    AuctionManager public auctionManager;
    ExecutionRouter public router;

    address public solver;

    function setUp() public {
        solver = makeAddr("solver");

        gateway = new IntentGateway();
        auctionManager = new AuctionManager(address(gateway));
        router = new ExecutionRouter(address(gateway), address(auctionManager));

        gateway.setAuctionManager(address(auctionManager));
        gateway.setExecutionRouter(address(router));
    }

    function testConstructor() public {
        assertEq(address(router.intentGateway()), address(gateway));
        assertEq(address(router.auctionManager()), address(auctionManager));
    }

    function testGetExecution() public {
        bytes32 intentId = keccak256("intent1");
        ExecutionRouter.Execution memory execution = router.getExecution(intentId);
        
        assertEq(execution.intentId, bytes32(0));
        assertEq(execution.solver, address(0));
        assertEq(execution.executedAt, 0);
        assertFalse(execution.success);
    }

    function testIsExecuted() public {
        bytes32 intentId = keccak256("intent1");
        assertFalse(router.isExecuted(intentId));
    }

    function testSimulateExecution() public {
        bytes32 intentId = keccak256("intent1");
        bytes[] memory callData = new bytes[](1);
        callData[0] = abi.encode(address(0x123), abi.encodeWithSignature("test()"));
        
        // This will return false because intent doesn't exist
        // In real usage, the intent would need to be properly set up
        vm.expectRevert("Intent not found");
        router.simulateExecution(intentId, callData);
    }
}

