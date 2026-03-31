// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract ReputationNFT is ERC721, Ownable {

    uint256 private _tokenIdCounter;

    // Maps address to their token ID
    mapping(address => uint256) public userToken;
    // Maps token ID to credit tier
    mapping(uint256 => string) public creditTier;

    event ReputationMinted(address indexed user, uint256 tokenId, string tier);

    constructor() ERC721("ProofFi Reputation", "PFIREP") Ownable(msg.sender) {}

    // Only LendingPool can mint
    function mintReputation(address user, uint256 score) external onlyOwner {
        // Non-transferable — one per address
        require(userToken[user] == 0, "Already has reputation NFT");

        _tokenIdCounter++;
        uint256 tokenId = _tokenIdCounter;

        _safeMint(user, tokenId);
        userToken[user] = tokenId;
        creditTier[tokenId] = _getTier(score);

        emit ReputationMinted(user, tokenId, creditTier[tokenId]);
    }

    function updateTier(address user, uint256 newScore) external onlyOwner {
        uint256 tokenId = userToken[user];
        require(tokenId != 0, "No reputation NFT found");
        creditTier[tokenId] = _getTier(newScore);
    }

    function _getTier(uint256 score) internal pure returns (string memory) {
        if (score >= 90) return "Platinum";
        if (score >= 80) return "Gold";
        if (score >= 70) return "Silver";
        return "Unrated";
    }

    // Make it non-transferable (soulbound)
    function _update(address to, uint256 tokenId, address auth) internal override returns (address) {
        address from = _ownerOf(tokenId);
        require(from == address(0), "Reputation NFT is non-transferable");
        return super._update(to, tokenId, auth);
    }
}