// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title SignatureVerifier
 * @notice Library for verifying ECDSA signatures
 */
library SignatureVerifier {
    /**
     * @notice Verify an ECDSA signature
     * @param hash The hash that was signed
     * @param signature The signature bytes
     * @param signer The expected signer address
     * @return Whether the signature is valid
     */
    function verify(
        bytes32 hash,
        bytes memory signature,
        address signer
    ) internal pure returns (bool) {
        if (signature.length != 65) {
            return false;
        }

        bytes32 r;
        bytes32 s;
        uint8 v;

        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }

        if (v < 27) {
            v += 27;
        }

        if (v != 27 && v != 28) {
            return false;
        }

        address recoveredSigner = ecrecover(hash, v, r, s);
        return recoveredSigner != address(0) && recoveredSigner == signer;
    }

    /**
     * @notice Recover the signer address from a signature
     * @param hash The hash that was signed
     * @param signature The signature bytes
     * @return The recovered signer address
     */
    function recover(
        bytes32 hash,
        bytes memory signature
    ) internal pure returns (address) {
        if (signature.length != 65) {
            return address(0);
        }

        bytes32 r;
        bytes32 s;
        uint8 v;

        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }

        if (v < 27) {
            v += 27;
        }

        if (v != 27 && v != 28) {
            return address(0);
        }

        return ecrecover(hash, v, r, s);
    }
}

