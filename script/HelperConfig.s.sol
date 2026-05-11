pragma solidity ^0.8.18;
import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MocksAggregatorV3Interface.sol";


contract HelperConfig is Script {

    //state variable
    NetworkConfig public activeNetworkConfig;
    MockV3Aggregator public mockPriceFeed;
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000e8;
    //state variable (end)

    struct NetworkConfig {
        address priceFeed ;
    } 

    constructor() {
        if(block.chainid == 11155111){
            activeNetworkConfig = getSepoliaNetworkConfig();
        }else {
            activeNetworkConfig = getAnvilNetworkConfig();
        } 
    }

    function getSepoliaNetworkConfig() public pure returns(NetworkConfig memory) {
        NetworkConfig memory sepoliaConfig = NetworkConfig({
            priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
        });
        return sepoliaConfig; 
    }


    function getAnvilNetworkConfig() public returns(NetworkConfig memory){
        if (activeNetworkConfig.priceFeed != address(0)){
            return activeNetworkConfig;
        }
        vm.startBroadcast();
        mockPriceFeed = new MockV3Aggregator(DECIMALS,INITIAL_PRICE);
        vm.stopBroadcast();

        NetworkConfig memory anvilConfig = NetworkConfig({
            priceFeed: address(mockPriceFeed)
        });
        return anvilConfig;
    }

     
}