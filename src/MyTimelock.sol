// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/governance/TimelockController.sol";

/**
 * @title  MyTimelock
 * @notice DAO ka safety layer.
 *
 *         Proposal pass hone ke baad seedha execute nahi hoti —
 *         pehle yahan queue hoti hai, minDelay ke baad execute hoti hai.
 *
 *         Roles:
 *         - PROPOSER_ROLE  → Governor contract (proposal queue kare)
 *         - EXECUTOR_ROLE  → address(0) = anyone execute kar sakta hai
 *         - CANCELLER_ROLE → Governor contract (emergency cancel)
 *         - ADMIN_ROLE     → deploy ke baad renounce karo (fully decentralized)
 */
contract MyTimelock is TimelockController {

    /**
     * @param minDelay   Minimum wait time queue ke baad (seconds mein)
     *                   e.g. 1 days = 86400
     * @param proposers  Governor contract address array
     * @param executors  [address(0)] = anyone execute kar sakta hai
     * @param admin      Deploy pe deployer, baad mein renounce karo
     */
    constructor(
        uint256 minDelay,
        address[] memory proposers,
        address[] memory executors,
        address admin
    ) TimelockController(minDelay, proposers, executors, admin) {}
}
