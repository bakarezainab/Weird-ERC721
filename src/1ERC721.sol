// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC1155/IERC1155.sol";

contract HybridNFT is ERC721 {
    // ERC1155-style storage
    mapping(address => mapping(uint256 => uint256)) private _balances;

    constructor() ERC721("HybridNFT", "HNFT") {}

    // ERC721 Mint
    function mintERC721(address to, uint256 tokenId) public {
        _mint(to, tokenId);
    }

    // ERC1155-style Mint
    function mintERC1155(address to, uint256 tokenId, uint256 amount) public {
        require(amount == 1, "HybridNFT: Only amount=1 allowed");
        _mint(to, tokenId);
        _balances[to][tokenId] = amount;
    }

    // ERC1155 Interface Compliance
    function balanceOf(address account, uint256 id) public view returns (uint256) {
        try this.ownerOf(id) returns (address owner) {
            return owner == account ? 1 : 0;
        } catch {
            return 0;
        }
    }

    // Minimal ERC1155 implementation
    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes calldata
    ) external {
        require(amount == 1, "HybridNFT: Only amount=1 allowed");
        transferFrom(from, to, id);
    }

    // Explicit interface support without full ERC1155 implementation
    function supportsInterface(bytes4 interfaceId) public view override(ERC721) returns (bool) {
        return 
            interfaceId == type(IERC1155).interfaceId || 
            super.supportsInterface(interfaceId);
    }
}