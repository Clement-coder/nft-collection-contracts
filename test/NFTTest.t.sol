// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/NFTCollection.sol";

contract NFTTest is Test {
    NFTCollection nft;
    address user1 = address(0x1);
    address user2 = address(0x2);
    
    function setUp() public {
        nft = new NFTCollection("Test NFT", "TNFT", 100, 0.01 ether);
        vm.deal(user1, 10 ether);
        vm.deal(user2, 5 ether);
    }
    
    function testMint() public {
        vm.prank(user1);
        nft.mint{value: 0.01 ether}(
            user1,
            "Test NFT #1",
            "A test NFT",
            "https://example.com/1.png"
        );
        
        assertEq(nft.ownerOf(0), user1);
        assertEq(nft.balanceOf(user1), 1);
        assertEq(nft.totalSupply(), 1);
    }
    
    function testTransfer() public {
        vm.prank(user1);
        nft.mint{value: 0.01 ether}(
            user1,
            "Test NFT #1",
            "A test NFT",
            "https://example.com/1.png"
        );
        
        vm.prank(user1);
        nft.transferFrom(user1, user2, 0);
        
        assertEq(nft.ownerOf(0), user2);
        assertEq(nft.balanceOf(user1), 0);
        assertEq(nft.balanceOf(user2), 1);
    }
    
    function testApproval() public {
        vm.prank(user1);
        nft.mint{value: 0.01 ether}(
            user1,
            "Test NFT #1",
            "A test NFT",
            "https://example.com/1.png"
        );
        
        vm.prank(user1);
        nft.approve(user2, 0);
        
        assertEq(nft.getApproved(0), user2);
        
        vm.prank(user2);
        nft.transferFrom(user1, user2, 0);
        
        assertEq(nft.ownerOf(0), user2);
    }
    
    function testTokenURI() public {
        vm.prank(user1);
        nft.mint{value: 0.01 ether}(
            user1,
            "Test NFT #1",
            "A test NFT",
            "https://example.com/1.png"
        );
        
        string memory uri = nft.tokenURI(0);
        assertTrue(bytes(uri).length > 0);
    }
}
