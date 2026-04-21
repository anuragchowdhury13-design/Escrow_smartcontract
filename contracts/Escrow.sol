// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title Escrow
 * @dev Three-party escrow: Buyer deposits ETH, Arbiter approves/refunds, Seller receives.
 */
contract Escrow {

    address public buyer;
    address public seller;
    address public arbiter;

    uint256 public depositAmount;
    bool public isDeposited;
    bool public isCompleted;
    bool public isRefunded;

    event Deposited(address indexed buyer, uint256 amount);
    event Approved(address indexed arbiter, address indexed seller, uint256 amount);
    event Refunded(address indexed arbiter, address indexed buyer, uint256 amount);

    modifier onlyBuyer() {
        require(msg.sender == buyer, "Only buyer can call this");
        _;
    }

    modifier onlyArbiter() {
        require(msg.sender == arbiter, "Only arbiter can call this");
        _;
    }

    modifier notCompleted() {
        require(!isCompleted && !isRefunded, "Deal already settled");
        _;
    }

    constructor(address _seller, address _arbiter) {
        require(_seller != address(0), "Invalid seller");
        require(_arbiter != address(0), "Invalid arbiter");
        require(_seller != msg.sender, "Buyer cannot be seller");
        require(_arbiter != msg.sender, "Buyer cannot be arbiter");

        buyer   = msg.sender;
        seller  = _seller;
        arbiter = _arbiter;
    }

    function deposit() external payable onlyBuyer notCompleted {
        require(!isDeposited, "Already deposited");
        require(msg.value > 0, "Must send ETH");

        depositAmount = msg.value;
        isDeposited   = true;

        emit Deposited(msg.sender, msg.value);
    }

    function approve() external onlyArbiter notCompleted {
        require(isDeposited, "Nothing deposited yet");

        isCompleted = true;
        uint256 amount = address(this).balance;

        (bool sent, ) = seller.call{value: amount}("");
        require(sent, "Transfer to seller failed");

        emit Approved(msg.sender, seller, amount);
    }

    function refund() external onlyArbiter notCompleted {
        require(isDeposited, "Nothing deposited yet");

        isRefunded = true;
        uint256 amount = address(this).balance;

        (bool sent, ) = buyer.call{value: amount}("");
        require(sent, "Transfer to buyer failed");

        emit Refunded(msg.sender, buyer, amount);
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}