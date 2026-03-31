// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract InterestRateModel {

    // Base rate: 2% per year
    uint256 public constant BASE_RATE = 2e16;
    // Multiplier: rates go up as utilization increases
    uint256 public constant MULTIPLIER = 20e16;
    // Verified borrowers get a 25% discount
    uint256 public constant VERIFIED_DISCOUNT = 25;

    // Returns borrow rate based on pool utilization
    function getBorrowRate(
        uint256 totalBorrows,
        uint256 totalSupply,
        bool isVerified
    ) external pure returns (uint256) {
        if (totalSupply == 0) return BASE_RATE;

        uint256 utilization = (totalBorrows * 1e18) / totalSupply;
        uint256 rate = BASE_RATE + (MULTIPLIER * utilization) / 1e18;

        // Verified ZK borrowers get a discount
        if (isVerified) {
            rate = rate - (rate * VERIFIED_DISCOUNT) / 100;
        }

        return rate;
    }

    // Returns utilization rate of the pool
    function getUtilizationRate(
        uint256 totalBorrows,
        uint256 totalSupply
    ) external pure returns (uint256) {
        if (totalSupply == 0) return 0;
        return (totalBorrows * 1e18) / totalSupply;
    }
}