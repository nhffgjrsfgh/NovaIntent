// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IntentGateway} from "../src/core/IntentGateway.sol";
import {AuctionManager} from "../src/core/AuctionManager.sol";
import {ExecutionRouter} from "../src/core/ExecutionRouter.sol";
import {ReputationRegistry} from "../src/core/ReputationRegistry.sol";
import {SettlementModule} from "../src/core/SettlementModule.sol";

contract SettlementModuleTest is Test {
    IntentGateway public gateway;
    AuctionManager public auctionManager;
    ExecutionRouter public router;
    ReputationRegistry public reputation;
    SettlementModule public settlement;

    address public treasury;
    address public admin;

    function setUp() public {
        admin = address(this);
        treasury = makeAddr("treasury");

        gateway = new IntentGateway();
        auctionManager = new AuctionManager(address(gateway));
        router = new ExecutionRouter(address(gateway), address(auctionManager));
        reputation = new ReputationRegistry();
        settlement = new SettlementModule(
            address(gateway),
            address(auctionManager),
            address(router),
            address(reputation),
            treasury
        );

        gateway.setAuctionManager(address(auctionManager));
        gateway.setExecutionRouter(address(router));
        reputation.authorizeUpdater(address(settlement));
    }

    function testConstructor() public {
        assertEq(address(settlement.intentGateway()), address(gateway));
        assertEq(address(settlement.auctionManager()), address(auctionManager));
        assertEq(address(settlement.executionRouter()), address(router));
        assertEq(address(settlement.reputationRegistry()), address(reputation));
        assertEq(settlement.treasury(), treasury);
        assertEq(settlement.admin(), address(this));
    }

    function testConstants() public {
        assertEq(settlement.PROTOCOL_FEE_BPS(), 50);
        assertEq(settlement.BONUS_THRESHOLD_BPS(), 500);
        assertEq(settlement.BASIS_POINTS(), 10000);
    }

    function testUpdateTreasury() public {
        address newTreasury = makeAddr("newTreasury");
        settlement.updateTreasury(newTreasury);
        assertEq(settlement.treasury(), newTreasury);
    }

    function testCannotUpdateTreasuryToZero() public {
        vm.expectRevert("Invalid treasury");
        settlement.updateTreasury(address(0));
    }

    function testIsSettled() public {
        bytes32 intentId = keccak256("intent1");
        assertFalse(settlement.isSettled(intentId));
    }

    function testProtocolFeesTracking() public {
        assertEq(settlement.protocolFeesCollected(), 0);
    }
}

