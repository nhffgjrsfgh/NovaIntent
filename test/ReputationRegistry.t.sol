// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ReputationRegistry} from "../src/core/ReputationRegistry.sol";

contract ReputationRegistryTest is Test {
    ReputationRegistry public registry;
    address public admin;
    address public updater;
    address public solver;

    function setUp() public {
        admin = address(this);
        updater = makeAddr("updater");
        solver = makeAddr("solver");

        registry = new ReputationRegistry();
        registry.authorizeUpdater(updater);
    }

    function testConstructor() public {
        assertEq(registry.admin(), address(this));
        assertEq(registry.BASIS_POINTS(), 10000);
        assertEq(registry.MIN_EXECUTIONS_FOR_RATING(), 5);
    }

    function testAuthorizeUpdater() public {
        address newUpdater = makeAddr("newUpdater");
        registry.authorizeUpdater(newUpdater);
        assertTrue(registry.authorizedUpdaters(newUpdater));
    }

    function testRevokeUpdater() public {
        registry.revokeUpdater(updater);
        assertFalse(registry.authorizedUpdaters(updater));
    }

    function testRegisterSolver() public {
        uint256 initialStake = 10 ether;
        
        vm.prank(updater);
        registry.registerSolver(solver, initialStake);

        ReputationRegistry.SolverReputation memory rep = registry.getReputation(solver);
        assertEq(rep.stakeAmount, initialStake);
        assertTrue(rep.isActive);
    }

    function testCannotRegisterSolverTwice() public {
        vm.startPrank(updater);
        registry.registerSolver(solver, 10 ether);
        
        vm.expectRevert("Already registered");
        registry.registerSolver(solver, 5 ether);
        vm.stopPrank();
    }

    function testUpdateReputation() public {
        vm.startPrank(updater);
        registry.registerSolver(solver, 10 ether);
        registry.updateReputation(solver, true, 100000, 50);
        vm.stopPrank();

        ReputationRegistry.SolverReputation memory rep = registry.getReputation(solver);
        assertEq(rep.totalExecutions, 1);
        assertEq(rep.successfulExecutions, 1);
        assertEq(rep.failedExecutions, 0);
    }

    function testGetSuccessRate() public {
        vm.startPrank(updater);
        registry.registerSolver(solver, 10 ether);
        registry.updateReputation(solver, true, 100000, 50);
        registry.updateReputation(solver, true, 100000, 50);
        registry.updateReputation(solver, false, 100000, 50);
        vm.stopPrank();

        uint256 successRate = registry.getSuccessRate(solver);
        assertEq(successRate, 6666); // 2/3 * 10000
    }

    function testIsReliable() public {
        vm.startPrank(updater);
        registry.registerSolver(solver, 10 ether);
        
        // Add 10 successful executions
        for (uint i = 0; i < 10; i++) {
            registry.updateReputation(solver, true, 100000, 50);
        }
        vm.stopPrank();

        assertTrue(registry.isReliable(solver));
    }

    function testDeactivateSolver() public {
        vm.startPrank(updater);
        registry.registerSolver(solver, 10 ether);
        registry.deactivateSolver(solver);
        vm.stopPrank();

        ReputationRegistry.SolverReputation memory rep = registry.getReputation(solver);
        assertFalse(rep.isActive);
    }
}

