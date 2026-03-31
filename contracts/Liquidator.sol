// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Liquidator {

    // Health factor below this triggers liquidation (1.0 = 1e18)
    uint256 public constant LIQUIDATION_THRESHOLD = 1e18;
    // Liquidators get 5% bonus
    uint256 public constant LIQUIDATION_BONUS = 5;

    event LiquidationTriggered(address indexed borrower, address indexed liquidator, uint256 amount);

    // Check if a position is liquidatable
    function isLiquidatable(
        uint256 collateral,
        uint256 borrowed,
        bool isVerified
    ) public pure returns (bool) {
        if (borrowed == 0) return false;
        uint256 maxBorrow = isVerified ? collateral * 2 : collateral;
        return borrowed > maxBorrow;
    }

    // Calculate how much collateral a liquidator receives
    function liquidationAmount(
        uint256 borrowed
    ) public pure returns (uint256) {
        return borrowed + (borrowed * LIQUIDATION_BONUS) / 100;
    }
}