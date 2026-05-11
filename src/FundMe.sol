// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.18;
import {PriceConverter} from "./PriceConverter.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";


contract FundMe {

    using PriceConverter for uint256 ;

    //errors
    error NotOwner();
    error NotValue();
    //

    //modifier
    modifier OnlyOwner() {
        if(msg.sender != I_OWNER) revert NotOwner();
        _;
    }

    // modifier OnlyValue() {
    //     if (msg.value.getEthConversionRateInUsd() < MINIMUM_VALUE) revert NotValue();
    //     _;
    // }


    //address & mappings
    address[] private s_funders;
    mapping (address => uint256) private s_addressToAmountFunded; 
    //address & mappings (end)

    //state variables which are immutable or constants
    address private immutable I_OWNER;
    uint256  public constant MINIMUM_VALUE = 5e18;
    AggregatorV3Interface private s_priceFeed;
    //state variables which are immutable or constants (end)

    //constructor(runs once before deployment)
    //constructor takes in an chainlink pricefeed address
    //makes whoever calls the contract the owner (msg.sender) 
     constructor(address priceFeed){
        I_OWNER = msg.sender;
        s_priceFeed = AggregatorV3Interface(priceFeed);
     }
    //constructor(ends)

    //function that allows users to send money to an account 
    function fund() public payable {
        //sender must have more money than the minimum value or else return error
        require(msg.value.getConversionRate(s_priceFeed) >= MINIMUM_VALUE, "Not Enough Money!!!" );
        s_addressToAmountFunded[msg.sender] += msg.value;
        // pushes msg.sender to an funders array of other funders  
        s_funders.push(msg.sender);
    }

    function getVersion() public view returns(uint256) {
       return s_priceFeed.version();
    }

    function cheaperWithdraw() public OnlyOwner {
        uint256 fundersLength = s_funders.length;
        uint256 funderIndex;
         for(funderIndex = 0; funderIndex < fundersLength; funderIndex++ ){
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0; 
    }

        s_funders = new address[](0);
        // Transfer vs call vs Send
        // payable(msg.sender).transfer(address(this).balance);
        (bool success,) = I_OWNER.call{value: address(this).balance}("");
        require(success);
    }

    //allows users to withdraw their money
    function withdraw() public OnlyOwner{
        // address[] public funders
        uint256 funderIndex;
        for(funderIndex = 0;funderIndex < s_funders.length; funderIndex++ ){
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0; 
        } 

        s_funders = new address[](0);
        // Transfer vs call vs Send
        // payable(msg.sender).transfer(address(this).balance);
        (bool success,) = I_OWNER.call{value: address(this).balance}("");
        require(success);
    }

    //view / pure functions (getters)
    function getAddressToAmountFunded(address fundingAddress) external view returns(uint256) {
        return s_addressToAmountFunded[fundingAddress];
    }

    function getFunder(uint256 index) external view returns(address) {
        return s_funders[index];
    }

    function getOwner() external view returns(address) {
        return I_OWNER;
    } 
}


