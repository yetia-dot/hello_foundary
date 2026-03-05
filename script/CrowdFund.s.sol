// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {CrowdFund} from "../src/crowdFund.sol";

contract CrowdFundScript is Script {
    CrowdFund public crowdFund;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        crowdFund = new CrowdFund();

        vm.stopBroadcast();
    }
}

