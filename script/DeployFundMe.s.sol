// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.18;
import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
//deploys the contract on a live environment 
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {

    function run() external returns(FundMe){
        HelperConfig helperConfig = new HelperConfig();
       address ethPriceInUsd = helperConfig.activeNetworkConfig(); 
        vm.startBroadcast();
        FundMe fundMe = new FundMe(ethPriceInUsd);
        vm.stopBroadcast();
        return fundMe;
    }
}

// 0x694AA1769357215DE4FAC081bf1f309aDC325306

