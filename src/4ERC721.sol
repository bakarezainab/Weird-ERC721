// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract CustomIDNFT is ERC721 {
    address public admin;
    
    constructor() ERC721("CustomIDNFT", "CID") {
        admin = msg.sender;
    }

    // VULNERABLE: Allows arbitrary large token IDs
    function mintWithCustomID(address to, uint256 tokenId) public {
        require(msg.sender == admin, "Only admin");
        _mint(to, tokenId);
    }

    // Encodes multiple parameters into a single token ID (like Sandbox)
    function mintEncodedAsset(
        address to,
        uint256 creatorId,
        uint256 assetType,
        uint256 serialNumber
    ) public returns (uint256) {
        require(msg.sender == admin, "Only admin");
        uint256 tokenId = (creatorId << 192) | (assetType << 128) | serialNumber;
        _mint(to, tokenId);
        return tokenId;
    }

    // VULNERABLE: Mint with max uint256 value (like Wrapped Number Board)
    function mintMaxValueToken(address to) public returns (uint256) {
        require(msg.sender == admin, "Only admin");
        uint256 tokenId = type(uint256).max;
        _mint(to, tokenId);
        return tokenId;
    }
}