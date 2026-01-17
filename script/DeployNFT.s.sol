// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Script.sol";
import "../src/NFTCollection.sol";

contract DeployNFT is Script {
    function run() external {
        vm.startBroadcast();
        
        NFTCollection nft = new NFTCollection(
            "CryptoArt Collection",
            "CAC",
            10000,
            0.01 ether
        );
        
        vm.stopBroadcast();
        
        console.log("NFTCollection deployed at:", address(nft));
    }
}
