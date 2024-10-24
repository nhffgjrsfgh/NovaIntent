// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {SolverStaking} from "../src/core/SolverStaking.sol";

contract SolverStakingTest is Test {
    SolverStaking public staking;
    address public treasury;
    address public solver;
    address public slasher;

    function setUp() public {
        treasury = makeAddr("treasury");
        solver = makeAddr("solver");
        slasher = makeAddr("slasher");

        staking = new SolverStaking(treasury);
        staking.authorizeSlasher(slasher);
    }

    function testConstructor() public {
        assertEq(staking.treasury(), treasury);
        assertEq(staking.admin(), address(this));
    }

    function testStakeConstants() public {
        assertEq(staking.MIN_STAKE(), 1 ether);
        assertEq(staking.SLASH_PERCENTAGE(), 1000);
        assertEq(staking.UNSTAKE_DELAY(), 7 days);
    }

    function testStake() public {
        vm.deal(solver, 10 ether);
        
        vm.prank(solver);
        staking.stake{value: 5 ether}();

        SolverStaking.Stake memory stake = staking.getStake(solver);
        assertEq(stake.amount, 5 ether);
        assertTrue(stake.isStaked);
    }

    function testCannotStakeWithInsufficientAmount() public {
        vm.deal(solver, 10 ether);
        
        vm.prank(solver);
        vm.expectRevert("Insufficient stake");
        staking.stake{value: 0.5 ether}();
    }

    function testCannotStakeTwice() public {
        vm.deal(solver, 10 ether);
        
        vm.startPrank(solver);
        staking.stake{value: 2 ether}();
        
        vm.expectRevert("Already staked");
        staking.stake{value: 2 ether}();
        vm.stopPrank();
    }

    function testAddStake() public {
        vm.deal(solver, 10 ether);
        
        vm.startPrank(solver);
        staking.stake{value: 2 ether}();
        staking.addStake{value: 1 ether}();
        vm.stopPrank();

        SolverStaking.Stake memory stake = staking.getStake(solver);
        assertEq(stake.amount, 3 ether);
    }

    function testRequestUnstake() public {
        vm.deal(solver, 10 ether);
        
        vm.startPrank(solver);
        staking.stake{value: 2 ether}();
        staking.requestUnstake();
        vm.stopPrank();

        SolverStaking.Stake memory stake = staking.getStake(solver);
        assertTrue(stake.unstakeRequestedAt > 0);
    }

    function testWithdrawAfterDelay() public {
        vm.deal(solver, 10 ether);
        
        vm.startPrank(solver);
        staking.stake{value: 2 ether}();
        staking.requestUnstake();
        
        // Fast forward 7 days
        vm.warp(block.timestamp + 7 days + 1);
        
        uint256 balanceBefore = solver.balance;
        staking.withdraw();
        uint256 balanceAfter = solver.balance;
        
        vm.stopPrank();

        assertEq(balanceAfter - balanceBefore, 2 ether);
    }

    function testSlashing() public {
        vm.deal(solver, 10 ether);
        
        vm.prank(solver);
        staking.stake{value: 10 ether}();

        uint256 treasuryBalanceBefore = treasury.balance;

        vm.prank(slasher);
        staking.slash(solver, "Failed execution");

        SolverStaking.Stake memory stake = staking.getStake(solver);
        assertEq(stake.amount, 9 ether); // 10% slashed
        assertEq(treasury.balance - treasuryBalanceBefore, 1 ether);
    }

    function testIsStaked() public {
        vm.deal(solver, 10 ether);
        
        assertFalse(staking.isStaked(solver));
        
        vm.prank(solver);
        staking.stake{value: 2 ether}();
        
        assertTrue(staking.isStaked(solver));
    }
}

