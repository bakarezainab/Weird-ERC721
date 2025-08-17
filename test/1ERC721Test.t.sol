// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/HybridNFT.sol";

contract HybridNFTTest is Test {
    HybridNFT nft;
    address user1 = address(0x1);
    address user2 = address(0x2);
    uint256 tokenId = 1;

    function setUp() public {
        nft = new HybridNFT();
    }

    function testInterfaceConfusion() public {
        // Mint as ERC721
        nft.mintERC721(user1, tokenId);

        // Check through ERC1155 interface
        assertEq(nft.balanceOf(user1, tokenId), 1);

        // Transfer through ERC1155 interface
        vm.prank(user1);
        nft.safeTransferFrom(user1, user2, tokenId, 1, "");

        // Verify transfer
        assertEq(nft.ownerOf(tokenId), user2);
        assertEq(nft.balanceOf(user1, tokenId), 0);
        assertEq(nft.balanceOf(user2, tokenId), 1);
    }

    function testInterfaceDetection() public {
        // Verify supports both interfaces
        assertTrue(nft.supportsInterface(type(IERC721).interfaceId));
        assertTrue(nft.supportsInterface(type(IERC1155).interfaceId));
    }
}

interface IERC721 {
    function ownerOf(uint256 tokenId) external view returns (address);
}

interface IERC1155 {
    function balanceOf(address account, uint256 id) external view returns (uint256);
    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes calldata data
    ) external;
}