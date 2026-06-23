// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Votes.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract GovToken is ERC20Votes, ERC20Permit, Ownable {

    event TokensMinted(address indexed to, uint256 amount);
    event TokensBurned(address indexed from, uint256 amount);

    constructor(address initialOwner, uint256 initialSupply)
        ERC20("MyDAO Token", "MDT")
        ERC20Permit("MyDAO Token")
        Ownable(initialOwner)
    {
        _mint(initialOwner, initialSupply);
        _delegate(initialOwner, initialOwner);
    }

    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
        emit TokensMinted(to, amount);
    }

    function burn(address from, uint256 amount) external onlyOwner {
        _burn(from, amount);
        emit TokensBurned(from, amount);
    }

    function votingPower(address account) external view returns (uint256) {
        return getVotes(account);
    }

    function pastVotingPower(address account, uint256 blockNumber)
        external view returns (uint256)
    {
        return getPastVotes(account, blockNumber);
    }

    // ERC20Votes and ERC20Permit both ultimately touch _update via ERC20
    function _update(address from, address to, uint256 value)
        internal override(ERC20, ERC20Votes)
    {
        super._update(from, to, value);
    }

    // nonces is declared in Nonces, inherited by ERC20Permit
    function nonces(address owner)
        public view override(ERC20Permit, Nonces)
        returns (uint256)
    {
        return super.nonces(owner);
    }
}