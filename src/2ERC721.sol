// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

interface ILegacyNFT {
    function ownerOf(uint256 tokenId) external view returns (address);
    function transfer(address to, uint256 tokenId) external;
}

contract WrappedLegacyNFT is ERC721 {
    ILegacyNFT public legacyNFT;
    mapping(uint256 => bool) public wrappedTokens;

    constructor(address _legacyNFT) ERC721("WrappedLegacy", "WLEG") {
        legacyNFT = ILegacyNFT(_legacyNFT);
    }

    // VULNERABLE: Doesn't check if token is already wrapped
    function wrap(uint256 tokenId) public {
        require(legacyNFT.ownerOf(tokenId) == msg.sender, "Not token owner");
        legacyNFT.transfer(address(this), tokenId);
        _mint(msg.sender, tokenId);
        wrappedTokens[tokenId] = true;
    }

    function unwrap(uint256 tokenId) public {
        require(ownerOf(tokenId) == msg.sender, "Not wrapper owner");
        _burn(tokenId);
        legacyNFT.transfer(msg.sender, tokenId);
        wrappedTokens[tokenId] = false;
    }

    // Problematic: Incomplete ERC721 compliance
    function supportsInterface(bytes4 interfaceId) public view override returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}