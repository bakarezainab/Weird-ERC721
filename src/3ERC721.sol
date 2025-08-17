// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721Enumerable.sol";

contract MultiCollectionNFT is ERC721, ERC721Enumerable {
    uint256 private _nextTokenId;
    mapping(uint256 => string) private _collectionNames;
    mapping(string => uint256) private _collectionSupply;

    constructor() ERC721("MultiCollection", "MULTI") {}

    function createCollection(string memory name, uint256 size) public {
        uint256 startId = _nextTokenId;
        for (uint256 i = 0; i < size; i++) {
            _safeMint(msg.sender, startId + i);
            _collectionNames[startId + i] = name;
        }
        _collectionSupply[name] = size;
        _nextTokenId += size;
    }

    // VULNERABLE: Shared approval space for all collections
    function setApprovalForAll(address operator, bool approved) public override(ERC721, IERC721) {
        super.setApprovalForAll(operator, approved);
    }

    // VULNERABLE: Returns total across all collections
    function totalSupply() public view override(ERC721Enumerable) returns (uint256) {
        return super.totalSupply();
    }

    function getCollectionSupply(string memory name) public view returns (uint256) {
        return _collectionSupply[name];
    }

    function getCollectionName(uint256 tokenId) public view returns (string memory) {
        return _collectionNames[tokenId];
    }

    // Required overrides
    function _increaseBalance(address account, uint128 amount) internal override(ERC721, ERC721Enumerable) {
        super._increaseBalance(account, amount);
    }

    function _update(address to, uint256 tokenId, address auth) internal override(ERC721, ERC721Enumerable) returns (address) {
        return super._update(to, tokenId, auth);
    }

    function supportsInterface(bytes4 interfaceId) public view override(ERC721, ERC721Enumerable) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}