// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

contract AdvancedCalculator {
    string public name = "Advanced Calculator";
    address public owner;
    uint public lastResult;

    enum Operation {
        Add,
        Subtract,
        Multiply,
        Divide,
        Modulo
    }

    struct Calculation {
        uint x;
        uint y;
        uint result;
        Operation operation;
        uint timestamp;
    }

    Calculation[] public history;

    event Calculated(
        address indexed user,
        uint x,
        uint y,
        uint result,
        Operation operation,
        uint timestamp
    );

    error DivisionByZero();
    error SubtractionUnderflow();

    constructor() {
        owner = msg.sender;
    }

    function add(uint x, uint y) public returns (uint) {
        uint result = x + y;
        _saveCalculation(x, y, result, Operation.Add);
        return result;
    }

    function subtract(uint x, uint y) public returns (uint) {
        if (y > x) {
            revert SubtractionUnderflow();
        }

        uint result = x - y;
        _saveCalculation(x, y, result, Operation.Subtract);
        return result;
    }

    function multiply(uint x, uint y) public returns (uint) {
        uint result = x * y;
        _saveCalculation(x, y, result, Operation.Multiply);
        return result;
    }

    function divide(uint x, uint y) public returns (uint) {
        if (y == 0) {
            revert DivisionByZero();
        }

        uint result = x / y;
        _saveCalculation(x, y, result, Operation.Divide);
        return result;
    }

    function modulo(uint x, uint y) public returns (uint) {
        if (y == 0) {
            revert DivisionByZero();
        }

        uint result = x % y;
        _saveCalculation(x, y, result, Operation.Modulo);
        return result;
    }

    function getHistoryLength() public view returns (uint) {
        return history.length;
    }

    function getCalculation(uint index)
        public
        view
        returns (
            uint x,
            uint y,
            uint result,
            Operation operation,
            uint timestamp
        )
    {
        Calculation memory calculation = history[index];

        return (
            calculation.x,
            calculation.y,
            calculation.result,
            calculation.operation,
            calculation.timestamp
        );
    }

    function resetLastResult() public {
        require(msg.sender == owner, "Only owner can reset");

        lastResult = 0;
    }

    function _saveCalculation(
        uint x,
        uint y,
        uint result,
        Operation operation
    ) internal {
        lastResult = result;

        history.push(
            Calculation({
                x: x,
                y: y,
                result: result,
                operation: operation,
                timestamp: block.timestamp
            })
        );

        emit Calculated(
            msg.sender,
            x,
            y,
            result,
            operation,
            block.timestamp
        );
    }
}