// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ArrayUtils
 * @notice Utility functions for array operations
 */
library ArrayUtils {
    /**
     * @notice Check if array contains an address
     * @param array The array to search
     * @param value The value to find
     * @return True if value exists in array
     */
    function contains(address[] memory array, address value) internal pure returns (bool) {
        for (uint256 i = 0; i < array.length; i++) {
            if (array[i] == value) {
                return true;
            }
        }
        return false;
    }

    /**
     * @notice Remove an address from array (maintains order)
     * @param array The array to modify
     * @param value The value to remove
     * @return New array without the value
     */
    function remove(address[] memory array, address value) 
        internal 
        pure 
        returns (address[] memory) 
    {
        uint256 length = array.length;
        address[] memory result = new address[](length - 1);
        uint256 j = 0;
        
        for (uint256 i = 0; i < length; i++) {
            if (array[i] != value) {
                result[j] = array[i];
                j++;
            }
        }
        
        return result;
    }

    /**
     * @notice Get unique addresses from array
     * @param array The array to process
     * @return Array with unique addresses only
     */
    function unique(address[] memory array) internal pure returns (address[] memory) {
        if (array.length == 0) {
            return array;
        }

        address[] memory temp = new address[](array.length);
        uint256 uniqueCount = 0;

        for (uint256 i = 0; i < array.length; i++) {
            bool isDuplicate = false;
            for (uint256 j = 0; j < uniqueCount; j++) {
                if (temp[j] == array[i]) {
                    isDuplicate = true;
                    break;
                }
            }
            if (!isDuplicate) {
                temp[uniqueCount] = array[i];
                uniqueCount++;
            }
        }

        address[] memory result = new address[](uniqueCount);
        for (uint256 i = 0; i < uniqueCount; i++) {
            result[i] = temp[i];
        }

        return result;
    }
}

