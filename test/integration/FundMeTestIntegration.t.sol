// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.18;

import {Test,console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interactions.s.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract InteractionTest is Test {

    //state variables
    FundMe public fundMe;
    DeployFundMe public deployFundMe;

    //constant variables
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether;

    //creating a user in foundry cheatcode
    address USER = makeAddr("USER");

    function setUp() external {
        // 
        deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        //foundry cheatcode that sets the users balance  
        vm.deal(USER, STARTING_BALANCE);
    }

    function testUserCanFundAndOwnerCanWithdraw() public {

        // state variables that hold both te user and owner balance  
        uint256 preUserBalance = address(USER).balance;
        uint256 preOwnerBalance = address(fundMe.getOwner()).balance;

        //simulate funding the users balance 
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE} (); 

        //creates a state variable that holds an instance of withdrawFundMe  
        WithdrawFundMe withdrawFundMe = new WithdrawFundMe();
        //calling the function .withdrawFundMe and passing in fundMe    
        withdrawFundMe.withdrawFundMe(address(fundMe));

        //state variable that hold the current value of both user and owner after the withdraw  
        uint256 afterUserBalance = address(USER).balance;
        uint256 afterOwnerBalance = address(fundMe.getOwner()).balance;

        //assert if fundMe ballance equals 0
        assert(address(fundMe).balance == 0);
        assertEq(afterUserBalance + SEND_VALUE, preUserBalance);
        assertEq(preOwnerBalance + SEND_VALUE, afterOwnerBalance);   
    } 

}
