// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IntentGateway} from "../src/core/IntentGateway.sol";
import {IIntent} from "../src/interfaces/IIntent.sol";

contract IntentGatewayTest is Test {
    IntentGateway public gateway;
    address public user;
    address public auctionManager;
    address public executionRouter;

    function setUp() public {
        gateway = new IntentGateway();
        user = makeAddr("user");
        auctionManager = makeAddr("auctionManager");
        executionRouter = makeAddr("executionRouter");

        gateway.setAuctionManager(auctionManager);
        gateway.setExecutionRouter(executionRouter);
    }

    function testConstructor() public {
        assertEq(gateway.admin(), address(this));
        assertEq(gateway.NAME(), "NovaIntent");
        assertEq(gateway.VERSION(), "1.0.0");
    }

    function testSetAuctionManager() public {
        address newManager = makeAddr("newManager");
        gateway.setAuctionManager(newManager);
        assertEq(gateway.auctionManager(), newManager);
    }

    function testSetExecutionRouter() public {
        address newRouter = makeAddr("newRouter");
        gateway.setExecutionRouter(newRouter);
        assertEq(gateway.executionRouter(), newRouter);
    }

    function testUserNonceTracking() public {
        assertEq(gateway.userNonces(user), 0);
    }

    function testTransferAdmin() public {
        address newAdmin = makeAddr("newAdmin");
        gateway.transferAdmin(newAdmin);
        assertEq(gateway.admin(), newAdmin);
    }

    function testCannotSetInvalidAuctionManager() public {
        vm.expectRevert("Invalid address");
        gateway.setAuctionManager(address(0));
    }

    function testCannotSetInvalidExecutionRouter() public {
        vm.expectRevert("Invalid address");
        gateway.setExecutionRouter(address(0));
    }

    function testOnlyAdminCanSetAuctionManager() public {
        vm.prank(user);
        vm.expectRevert("Only admin");
        gateway.setAuctionManager(makeAddr("newManager"));
    }
}

