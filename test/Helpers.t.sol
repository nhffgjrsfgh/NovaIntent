// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IIntent} from "../src/interfaces/IIntent.sol";

/**
 * @title Helpers
 * @notice Test helper functions
 */
contract Helpers is Test {
    /**
     * @notice Create a sample intent for testing
     */
    function createSampleIntent(
        address user,
        uint256 nonce
    ) internal view returns (IIntent.Intent memory) {
        IIntent.Intent memory intent;
        intent.user = user;
        intent.nonce = nonce;
        intent.deadline = block.timestamp + 1 hours;
        intent.targetData = abi.encode("test");
        intent.maxFee = 0.1 ether;
        intent.status = IIntent.IntentStatus.Pending;
        intent.createdAt = block.timestamp;
        
        return intent;
    }

    /**
     * @notice Generate random salt
     */
    function generateSalt() internal view returns (bytes32) {
        return keccak256(abi.encodePacked(block.timestamp, block.prevrandao));
    }

    /**
     * @notice Create commitment hash
     */
    function createCommitment(
        address solver,
        uint256 fee,
        uint256 gasEstimate,
        bytes32 salt
    ) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(solver, fee, gasEstimate, salt));
    }
}

