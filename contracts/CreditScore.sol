// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract CreditScore {

    mapping(address => uint256) public scores;
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    function setScore(address borrower, uint256 score) external {
        require(msg.sender == owner, "Not authorized");
        require(score <= 100, "Score must be 0-100");
        scores[borrower] = score;
    }

    function isEligible(address borrower) external view returns (bool) {
        return scores[borrower] >= 70;
    }
}