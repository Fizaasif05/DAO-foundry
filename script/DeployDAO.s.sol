// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/GovToken.sol";
import "../src/MyTimelock.sol";
import "../src/MyGovernor.sol";
import "../src/DAOTreasury.sol";

contract DeployDAO is Script {

    uint256 constant INITIAL_SUPPLY = 1_000_000e18;
    uint256 constant TIMELOCK_DELAY = 5 minutes;

    function run() external returns (
        GovToken    govToken,
        MyTimelock  timelock,
        MyGovernor  governor,
        DAOTreasury treasury
    ) {
        address deployer = vm.envAddress("DEPLOYER_ADDRESS");
        vm.startBroadcast();

        // ── Step 1: GovToken ──────────────────────────────────────────────
        govToken = new GovToken(deployer, INITIAL_SUPPLY);
        console.log("GovToken  :", address(govToken));

        // ── Step 2: Timelock ──────────────────────────────────────────────
        address[] memory proposers = new address[](0);
        address[] memory executors = new address[](1);
        executors[0] = address(0);

        timelock = new MyTimelock(
            TIMELOCK_DELAY,
            proposers,
            executors,
            deployer
        );
        console.log("Timelock  :", address(timelock));

        // ── Step 3: Governor ──────────────────────────────────────────────
        governor = new MyGovernor(govToken, timelock);
        console.log("Governor  :", address(governor));

        // ── Step 4: Treasury — Timelock ka address do ────────────────────
        treasury = new DAOTreasury(address(timelock));
        console.log("Treasury  :", address(treasury));

        // ── Step 5: Roles ─────────────────────────────────────────────────
        timelock.grantRole(timelock.PROPOSER_ROLE(),  address(governor));
        timelock.grantRole(timelock.CANCELLER_ROLE(), address(governor));
        console.log("Roles set");

        // ── Step 6: GovToken ownership Timelock ko ────────────────────────
        govToken.transferOwnership(address(timelock));
        console.log("GovToken ownership -> Timelock");

        // ── Step 7: Admin renounce ────────────────────────────────────────
        timelock.renounceRole(timelock.DEFAULT_ADMIN_ROLE(), deployer);
        console.log("Timelock admin renounced");

        vm.stopBroadcast();

        console.log("\n========== DAO DEPLOYED ==========");
        console.log("GovToken :", address(govToken));
        console.log("Timelock :", address(timelock));
        console.log("Governor :", address(governor));
        console.log("Treasury :", address(treasury));
        console.log("==================================");
    }
}