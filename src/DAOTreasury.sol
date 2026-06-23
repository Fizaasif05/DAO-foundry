// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/**
 * @title  DAOTreasury
 * @notice DAO ka bank account.
 *         - ETH aur ERC20 tokens store karta hai
 *         - Sirf Timelock access kar sakta hai
 *         - Koi bhi direct withdraw nahi kar sakta
 */
contract DAOTreasury {

    // ─── State ─────────────────────────────────────────────────────────────
    address public timelock;

    // ─── Events ────────────────────────────────────────────────────────────
    event ETHDeposited(address indexed from, uint256 amount);
    event ETHTransferred(address indexed to, uint256 amount);
    event ERC20Transferred(address indexed token, address indexed to, uint256 amount);

    // ─── Modifier ──────────────────────────────────────────────────────────
    modifier onlyTimelock() {
        require(msg.sender == timelock, "Only Timelock can call");
        _;
    }

    // ─── Constructor ───────────────────────────────────────────────────────
    constructor(address _timelock) {
        require(_timelock != address(0), "Invalid timelock");
        timelock = _timelock;
    }

    // ─── Receive ETH ───────────────────────────────────────────────────────
    receive() external payable {
        emit ETHDeposited(msg.sender, msg.value);
    }

    // ─── Governed Functions (sirf Timelock) ────────────────────────────────

    /**
     * @notice ETH transfer karo — sirf DAO governance se
     */
    function transferETH(address payable to, uint256 amount)
        external onlyTimelock
    {
        require(to != address(0), "Invalid address");
        require(address(this).balance >= amount, "Insufficient ETH");
        to.transfer(amount);
        emit ETHTransferred(to, amount);
    }

    /**
     * @notice ERC20 token transfer karo — sirf DAO governance se
     */
    function transferERC20(address token, address to, uint256 amount)
        external onlyTimelock
    {
        require(to != address(0), "Invalid address");
        require(token != address(0), "Invalid token");
        IERC20(token).transfer(to, amount);
        emit ERC20Transferred(token, to, amount);
    }

    // ─── View Functions ────────────────────────────────────────────────────

    /// @notice Treasury mein kitna ETH hai
    function ethBalance() external view returns (uint256) {
        return address(this).balance;
    }

    /// @notice Treasury mein kisi token ka balance
    function tokenBalance(address token) external view returns (uint256) {
        return IERC20(token).balanceOf(address(this));
    }
}
