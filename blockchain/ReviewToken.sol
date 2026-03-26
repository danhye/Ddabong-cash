// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ReviewToken {

    string public name = "ReviewToken";
    string public symbol = "RVT";
    uint8 public decimals = 0;

    uint256 public totalSupply;

    address public owner;

    mapping(address => uint256) public balanceOf;

    event Transfer(address indexed from, address indexed to, uint256 value);

    constructor() {
        owner = msg.sender;
    }

    // 🔥 토큰 발행 (관리자만)
    function mint(address to, uint256 amount) external {
        require(msg.sender == owner, "Only owner");

        balanceOf[to] += amount;
        totalSupply += amount;

        emit Transfer(address(0), to, amount);
    }

    // 🔥 토큰 전송
    function transfer(address to, uint256 amount) external returns (bool) {
        require(balanceOf[msg.sender] >= amount, "Not enough balance");

        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;

        emit Transfer(msg.sender, to, amount);
        return true;
    }
}