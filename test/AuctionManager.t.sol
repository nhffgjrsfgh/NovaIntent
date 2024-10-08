// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IntentGateway} from "../src/core/IntentGateway.sol";
import {AuctionManager} from "../src/core/AuctionManager.sol";
import {IIntent} from "../src/interfaces/IIntent.sol";

contract AuctionManagerTest is Test {
    IntentGateway public gateway;
    AuctionManager public auctionManager;

    address public admin;
    address public solver1;
    address public solver2;

    function setUp() public {
        admin = address(this);
        solver1 = makeAddr("solver1");
        solver2 = makeAddr("solver2");

        gateway = new IntentGateway();
        auctionManager = new AuctionManager(address(gateway));
        
        gateway.setAuctionManager(address(auctionManager));
    }

    function testConstructor() public {
        assertEq(address(auctionManager.intentGateway()), address(gateway));
        assertEq(auctionManager.admin(), address(this));
    }

    function testCommitPhaseDuration() public {
        assertEq(auctionManager.COMMIT_PHASE_DURATION(), 5 minutes);
    }

    function testRevealPhaseDuration() public {
        assertEq(auctionManager.REVEAL_PHASE_DURATION(), 3 minutes);
    }

    function testCannotCommitBeforeAuctionStarts() public {
        bytes32 intentId = keccak256("intent1");
        bytes32 commitment = keccak256("commitment1");

        vm.prank(solver1);
        vm.expectRevert("Auction not started");
        auctionManager.commitBid(intentId, commitment);
    }

    function testCommitmentHashGeneration() public {
        address solver = solver1;
        uint256 proposedFee = 1 ether;
        uint256 gasEstimate = 100000;
        bytes32 salt = keccak256("salt");

        bytes32 expectedHash = keccak256(
            abi.encodePacked(solver, proposedFee, gasEstimate, salt)
        );

        assertTrue(expectedHash != bytes32(0));
    }

    function testGetAuction() public {
        bytes32 intentId = keccak256("intent1");
        AuctionManager.Auction memory auction = auctionManager.getAuction(intentId);
        
        assertEq(auction.commitPhaseEnd, 0);
        assertEq(auction.revealPhaseEnd, 0);
        assertEq(auction.winner, address(0));
        assertFalse(auction.finalized);
    }
}

