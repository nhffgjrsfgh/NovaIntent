// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IntentHashLib} from "../src/libraries/IntentHashLib.sol";
import {SignatureVerifier} from "../src/libraries/SignatureVerifier.sol";
import {Math} from "../src/libraries/Math.sol";
import {IIntent} from "../src/interfaces/IIntent.sol";

contract LibrariesTest is Test {
    using Math for uint256;

    function testIntentHashLib() public {
        bytes32 intentId = IntentHashLib.generateIntentId(
            address(this),
            1,
            block.timestamp
        );
        
        assertTrue(intentId != bytes32(0));
    }

    function testDomainSeparator() public {
        bytes32 separator = IntentHashLib.domainSeparator(
            "NovaIntent",
            "1.0.0",
            block.chainid,
            address(this)
        );
        
        assertTrue(separator != bytes32(0));
    }

    function testMathPercentage() public {
        uint256 value = 10000;
        uint256 percentage = 500; // 5%
        
        uint256 result = Math.percentageOf(value, percentage);
        assertEq(result, 500);
    }

    function testMathBasisPoints() public {
        uint256 numerator = 9000;
        uint256 denominator = 10000;
        
        uint256 bps = Math.basisPoints(numerator, denominator);
        assertEq(bps, 9000);
    }

    function testMathMin() public {
        assertEq(Math.min(10, 20), 10);
        assertEq(Math.min(20, 10), 10);
        assertEq(Math.min(15, 15), 15);
    }

    function testMathMax() public {
        assertEq(Math.max(10, 20), 20);
        assertEq(Math.max(20, 10), 20);
        assertEq(Math.max(15, 15), 15);
    }

    function testWeightedAverage() public {
        uint256 currentAvg = 100;
        uint256 count = 10;
        uint256 newValue = 150;
        
        uint256 newAvg = Math.weightedAverage(currentAvg, count, newValue);
        // (100 * 10 + 150) / 11 = 1150 / 11 = 104
        assertEq(newAvg, 104);
    }

    function testWeightedAverageFirstValue() public {
        uint256 newAvg = Math.weightedAverage(0, 0, 100);
        assertEq(newAvg, 100);
    }
}

