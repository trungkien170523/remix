// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

contract BankTransactionSimulator {
    address public owner;

    mapping(address => uint) private balances;

    event Deposited(address indexed account, uint amount, uint newBalance);
    event Withdrawn(address indexed account, uint amount, uint newBalance);
    event Transferred(
        address indexed from,
        address indexed to,
        uint amount,
        uint senderBalance,
        uint receiverBalance
    );

    error InvalidAmount();
    error InsufficientBalance();
    error InvalidReceiver();

    constructor() {
        owner = msg.sender;
    }

    // Xem số dư tài khoản của chính người gọi
    function getMyBalance() public view returns (uint) {
        return balances[msg.sender];
    }

    // Xem số dư của một tài khoản bất kỳ
    function getBalance(address account) public view returns (uint) {
        return balances[account];
    }

    // Nạp tiền vào tài khoản
    function deposit(uint amount) public {
        if (amount == 0) {
            revert InvalidAmount();
        }

        balances[msg.sender] += amount;

        emit Deposited(
            msg.sender,
            amount,
            balances[msg.sender]
        );
    }

    // Rút tiền khỏi tài khoản
    function withdraw(uint amount) public {
        if (amount == 0) {
            revert InvalidAmount();
        }

        if (balances[msg.sender] < amount) {
            revert InsufficientBalance();
        }

        balances[msg.sender] -= amount;

        emit Withdrawn(
            msg.sender,
            amount,
            balances[msg.sender]
        );
    }

    // Chuyển tiền sang tài khoản khác
    function transferMoney(address receiver, uint amount) public {
        if (receiver == address(0)) {
            revert InvalidReceiver();
        }

        if (receiver == msg.sender) {
            revert InvalidReceiver();
        }

        if (amount == 0) {
            revert InvalidAmount();
        }

        if (balances[msg.sender] < amount) {
            revert InsufficientBalance();
        }

        balances[msg.sender] -= amount;
        balances[receiver] += amount;

        emit Transferred(
            msg.sender,
            receiver,
            amount,
            balances[msg.sender],
            balances[receiver]
        );
    }
}