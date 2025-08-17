// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/MultiCollectionNFT.sol";

contract MultiCollectionNFTTest is Test {
    MultiCollectionNFT nft;
    address owner = address(0x1);
    address user1 = address(0x2);
    address user2 = address(0x3);
    address marketplace = address(0x4);

    function setUp() public {
        nft = new MultiCollectionNFT();
        
        // Create two collections (like CyberKongz Babies and OG)
        vm.prank(owner);
        nft.createCollection("CyberKongzBabies", 10);
        
        vm.prank(owner);
        nft.createCollection("CyberKongzOG", 10);
    }

    function testSharedApprovalVulnerability() public {
        // User1 owns token 5 (from Babies collection)
        vm.prank(owner);
        nft.transferFrom(owner, user1, 5);
        
        // User1 approves marketplace for their Babies token
        vm.prank(user1);
        nft.setApprovalForAll(marketplace, true);

        // Marketplace can now transfer ALL tokens from user1
        // Even tokens from different collections they may acquire later
        assertTrue(nft.isApprovedForAll(user1, marketplace));
    }

    function testEnumerationIssues() public {
        // Total supply shows ALL collections combined
        assertEq(nft.totalSupply(), 20);
        
        // But collection-specific supply is correct
        assertEq(nft.getCollectionSupply("CyberKongzBabies"), 10);
        assertEq(nft.getCollectionSupply("CyberKongzOG"), 10);

        // Token 15 is from OG collection
        assertEq(nft.getCollectionName(15), "CyberKongzOG");
    }

    function testNewCollectionBreaksEnumeration() public {
        // Add a new collection (like NextGen adding a second collection)
        vm.prank(owner);
        nft.createCollection("CyberKongzNextGen", 10);

        // Now totalSupply() returns 30, but enumerating across collections
        assertEq(nft.totalSupply(), 30);
        
        // Collection-specific supply still works
        assertEq(nft.getCollectionSupply("CyberKongzNextGen"), 10);
    }
}