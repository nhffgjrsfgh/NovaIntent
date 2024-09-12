// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IIntent} from "../interfaces/IIntent.sol";

/**
 * @title IntentHashLib
 * @notice Library for computing intent hashes and EIP-712 signatures
 */
library IntentHashLib {
    bytes32 public constant INTENT_TYPEHASH = keccak256(
        "Intent(bytes32 intentId,address user,uint256 nonce,uint256 deadline,bytes targetData,address[] allowedSolvers,uint256 maxFee)"
    );

    bytes32 public constant DOMAIN_TYPEHASH = keccak256(
        "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
    );

    /**
     * @notice Compute the hash of an intent
     * @param intent The intent to hash
     * @return The intent hash
     */
    function hash(IIntent.Intent memory intent) internal pure returns (bytes32) {
        return keccak256(
            abi.encode(
                INTENT_TYPEHASH,
                intent.intentId,
                intent.user,
                intent.nonce,
                intent.deadline,
                keccak256(intent.targetData),
                keccak256(abi.encodePacked(intent.allowedSolvers)),
                intent.maxFee
            )
        );
    }

    /**
     * @notice Compute the EIP-712 domain separator
     * @param name The contract name
     * @param version The contract version
     * @param chainId The chain ID
     * @param verifyingContract The contract address
     * @return The domain separator
     */
    function domainSeparator(
        string memory name,
        string memory version,
        uint256 chainId,
        address verifyingContract
    ) internal pure returns (bytes32) {
        return keccak256(
            abi.encode(
                DOMAIN_TYPEHASH,
                keccak256(bytes(name)),
                keccak256(bytes(version)),
                chainId,
                verifyingContract
            )
        );
    }

    /**
     * @notice Compute the EIP-712 typed data hash
     * @param intent The intent to hash
     * @param domainSep The domain separator
     * @return The typed data hash
     */
    function typedDataHash(
        IIntent.Intent memory intent,
        bytes32 domainSep
    ) internal pure returns (bytes32) {
        return keccak256(
            abi.encodePacked("\x19\x01", domainSep, hash(intent))
        );
    }

    /**
     * @notice Generate a unique intent ID
     * @param user The user address
     * @param nonce The user's nonce
     * @param timestamp The current timestamp
     * @return The intent ID
     */
    function generateIntentId(
        address user,
        uint256 nonce,
        uint256 timestamp
    ) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(user, nonce, timestamp));
    }
}

