// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./CreditScore.sol";
import "./Verifier.sol";

contract LendingPool {

    mapping(address => uint256) public deposits;
    mapping(address => uint256) public borrows;
    mapping(address => bool) public verifiedBorrowers;

    CreditScore public creditScore;
    Groth16Verifier public verifier;

    event Deposited(address indexed user, uint256 amount);
    event Borrowed(address indexed user, uint256 amount);
    event ProofVerified(address indexed user);

    constructor(address creditScoreAddress, address verifierAddress) {
        creditScore = CreditScore(creditScoreAddress);
        verifier = Groth16Verifier(verifierAddress);
    }

    function deposit() external payable {
        require(msg.value > 0, "Must deposit something");
        deposits[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    // Submit ZK proof to become a verified borrower
    function submitProof(
        uint[2] calldata _pA,
        uint[2][2] calldata _pB,
        uint[2] calldata _pC,
        uint[2] calldata _pubSignals
    ) external {
        require(verifier.verifyProof(_pA, _pB, _pC, _pubSignals), "Invalid proof");
        verifiedBorrowers[msg.sender] = true;
        emit ProofVerified(msg.sender);
    }

    function borrow(uint256 amount) external {
        uint256 collateral = deposits[msg.sender];
        require(collateral > 0, "No collateral deposited");

        if (verifiedBorrowers[msg.sender]) {
            // Verified borrowers can borrow up to 2x collateral
            require(amount <= collateral * 2, "Exceeds credit limit");
        } else {
            // Others can only borrow up to their collateral
            require(amount <= collateral, "Not enough collateral");
        }

        require(address(this).balance >= amount, "Not enough liquidity");
        borrows[msg.sender] += amount;
        payable(msg.sender).transfer(amount);
        emit Borrowed(msg.sender, amount);
    }

    function poolBalance() external view returns (uint256) {
        return address(this).balance;
    }
}