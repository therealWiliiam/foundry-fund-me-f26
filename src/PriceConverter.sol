pragma solidity ^0.8.18;
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

library PriceConverter {
    
    function getLatestPrice(AggregatorV3Interface priceFeed) internal view returns(uint256) {
        (,int256 answer,,,) = priceFeed.latestRoundData();
        return uint256(answer * 1e18); 
    } 

    

    function getConversionRate(uint256 ethAmount, AggregatorV3Interface priceFeed) internal view returns(uint256) {
        // takes Eth amount and converts to $
        uint256 ethPrice = getLatestPrice(priceFeed);
        uint256 conversionRate = (ethPrice * ethAmount) /1e18;
        return conversionRate;
   
    }

    
}