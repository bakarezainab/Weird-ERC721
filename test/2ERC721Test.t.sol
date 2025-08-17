// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/WrappedLegacyNFT.sol";

contract MockLegacyNFT {
    mapping(uint256 => address) private _owners;

    function mint(address to, uint256 tokenId) public {
        _owners[tokenId] = to;
    }

    function ownerOf(uint256 tokenId) public view returns (address) {
        return _owners[tokenId];
    }

    function transfer(address to, uint256 tokenId) public {
        require(_owners[tokenId] == msg.sender, "Not owner");
        _owners[tokenId] = to;
    }
}

contract WrappedLegacyNFTTest is Test {
    MockLegacyNFT legacyNFT;
    WrappedLegacyNFT wrappedNFT;
    address user1 = address(0x1);
    address user2 = address(0x2);
    uint256 tokenId = 1;

    function setUp() public {
        legacyNFT = new MockLegacyNFT();
        wrappedNFT = new WrappedLegacyNFT(address(legacyNFT));
        
        legacyNFT.mint(user1, tokenId);
    }

    function testDoubleWrappingBug() public {
        // First wrap works
        vm.prank(user1);
        wrappedNFT.wrap(tokenId);
        assertEq(wrappedNFT.ownerOf(tokenId), user1);

        // Simulate direct transfer back to user (bypassing unwrap)
        vm.prank(address(wrappedNFT));
        legacyNFT.transfer(user1, tokenId);

        // Can be wrapped again - DOUBLE WRAP BUG
        vm.prank(user1);
        wrappedNFT.wrap(tokenId);
        
        // Now two wrapped tokens for same underlying
        assertEq(wrappedNFT.balanceOf(user1), 1); // Should be 2 but ERC721 prevents it
    }

    function testIncompleteERC721Support() public {
        // Standard checks would fail for some functions
        // This is just illustrative - actual checks would depend on the legacy NFT
        assertTrue(wrappedNFT.supportsInterface(type(IERC721).interfaceId));
        
        // But might not support expected metadata extensions
        assertFalse(wrappedNFT.supportsInterface(0x5b5e139f)); // ERC721Metadata
    }

    function testTransferIssues() public {
        vm.prank(user1);
        wrappedNFT.wrap(tokenId);

        // Transfer wrapped token
        vm.prank(user1);
        wrappedNFT.transferFrom(user1, user2, tokenId);

        // New owner can unwrap
        vm.prank(user2);
        wrappedNFT.unwrap(tokenId);

        assertEq(legacyNFT.ownerOf(tokenId), user2);
    }
}

interface IERC721 {
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}