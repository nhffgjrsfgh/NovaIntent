// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Math
 * @notice Math utilities for the protocol
 */
library Math {
    /**
     * @notice Calculate percentage of a value
     * @param value The base value
     * @param percentage Percentage in basis points (1 bp = 0.01%)
     * @return The calculated percentage
     */
    function percentageOf(uint256 value, uint256 percentage) internal pure returns (uint256) {
        return (value * percentage) / 10000;
    }

    /**
     * @notice Calculate basis points between two values
     * @param numerator The numerator
     * @param denominator The denominator
     * @return Basis points (scaled by 10000)
     */
    function basisPoints(uint256 numerator, uint256 denominator) internal pure returns (uint256) {
        if (denominator == 0) return 0;
        return (numerator * 10000) / denominator;
    }

    /**
     * @notice Calculate weighted average
     * @param currentAverage Current average value
     * @param currentCount Current number of items
     * @param newValue New value to include
     * @return New weighted average
     * @dev Returns newValue if currentCount is 0
     */
    function weightedAverage(
        uint256 currentAverage,
        uint256 currentCount,
        uint256 newValue
    ) internal pure returns (uint256) {
        if (currentCount == 0) return newValue;
        return (currentAverage * currentCount + newValue) / (currentCount + 1);
    }

    /**
     * @notice Safe minimum of two values
     * @param a First value
     * @param b Second value
     * @return Minimum value
     */
    function min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }

    /**
     * @notice Safe maximum of two values
     * @param a First value
     * @param b Second value
     * @return Maximum value
     */
    function max(uint256 a, uint256 b) internal pure returns (uint256) {
        return a > b ? a : b;
    }
}

