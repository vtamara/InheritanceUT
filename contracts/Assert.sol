// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.23;

import "@openzeppelin/contracts/utils/Strings.sol";

import "hardhat/console.sol";

/**
 * Dynamic memory array implementation for AssertResult to facilitate unit test
 * implementation.
 */
library List {
    struct ARList {
        Assert.AssertResult[] elements;
        uint num;
    }

    function create(
        ARList memory _aList
    ) internal pure returns (ARList memory newList) {
        _aList.elements = new Assert.AssertResult[](4);
        _aList.num = 0;
        return _aList;
    }

    function _resizeUp(
        ARList memory _aList
    ) internal pure returns (ARList memory) {
        ARList memory newList;
        newList.elements = new Assert.AssertResult[](
            (_aList.elements.length * 3) / 2
        );
        for (uint i = 0; i < _aList.elements.length; i++) {
            newList.elements[i] = _aList.elements[i];
        }
        newList.num = _aList.num;
        return newList;
    }

    // Follow Solidity .pop() expectation to NOT return a value
    function pop(ARList memory _aList) internal pure returns (ARList memory) {
        _aList.num--;
        delete _aList.elements[_aList.num];
        return _aList;
    }

    function push(
        ARList memory _aList,
        Assert.AssertResult memory _result
    ) internal pure returns (ARList memory) {
        if (_aList.num == _aList.elements.length) {
            _aList = _resizeUp(_aList);
        }
        _aList.elements[_aList.num] = _result;
        _aList.num++;
        return _aList;
    }
}

contract Assert {
    struct AssertResult {
        bool passed;
        string assertionError;
        string returnedAsString;
        string expectedAsString;
        string methodName;
    }

    function _arrToString(
        uint[] memory arr
    ) internal pure returns (string memory) {
        string memory result = "[";

        for (uint i = 0; i < arr.length; i++) {
            if (i < arr.length - 1) {
                result = string.concat(result, Strings.toString(arr[i]), ", ");
            } else {
                result = string.concat(result, Strings.toString(arr[i]), "]");
            }
        }

        return result;
    }

    function _arrToString(
        address[] memory arr
    ) internal pure returns (string memory) {
        string memory result = "[";

        for (uint i = 0; i < arr.length; i++) {
            if (i < arr.length - 1) {
                result = string.concat(
                    result,
                    Strings.toHexString(uint160(arr[i]), 20),
                    ", "
                );
            } else {
                result = string.concat(
                    result,
                    Strings.toHexString(uint160(arr[i]), 20),
                    "]"
                );
            }
        }

        return result;
    }

    function _arrToString(
        string[] memory arr
    ) internal pure returns (string memory) {
        string memory result = "[";

        for (uint i = 0; i < arr.length; i++) {
            if (i < arr.length - 1) {
                result = string.concat(result, arr[i], ", ");
            } else {
                result = string.concat(result, arr[i], "]");
            }
        }

        return result;
    }

    function isTrue(bool a) public pure returns (AssertResult memory result) {
        result.passed = a;
        if (!result.passed) {
            result.assertionError = "AssertionError: result is not true";
        }
        result.returnedAsString = a == true ? "true" : "false";
        result.expectedAsString = "";
        result.methodName = "isTrue";
    }

    function isFalse(bool a) public pure returns (AssertResult memory result) {
        result.passed = !a;
        if (!result.passed) {
            result.assertionError = "AssertionError: result is not false";
        }
        result.returnedAsString = a == true ? "true" : "false";
        result.expectedAsString = "";
        result.methodName = "isFalse";
    }

    function equal(
        uint256 a,
        uint256 b
    ) public pure returns (AssertResult memory result) {
        result.passed = (a == b);
        if (!result.passed) {
            result.assertionError = string.concat(
                "AssertionError: ",
                Strings.toString(a),
                " is not equal to ",
                Strings.toString(b)
            );
        }
        result.returnedAsString = Strings.toString(a);
        result.expectedAsString = Strings.toString(b);
        result.methodName = "equal";
    }

    // TODO

    // function equal(int256 a, int256 b) public returns (AssertResult memory result) {

    // }

    // function equal(bool a, bool b) public returns (AssertResult memory result) {

    // }

    function equal(
        address a,
        address b
    ) public pure returns (AssertResult memory result) {
        result.passed = (a == b);
        string memory aString = Strings.toHexString(uint160(a), 20);
        string memory bString = Strings.toHexString(uint160(b), 20);
        if (!result.passed) {
            result.assertionError = string.concat(
                "AssertionError: ",
                aString,
                " is not equal to ",
                bString
            );
        }
        result.returnedAsString = aString;
        result.expectedAsString = bString;
        result.methodName = "equal";
    }

    // function equal(bytes32 a, bytes32 b) public returns (AssertResult memory result) {

    // }

    function equal(
        bytes memory a,
        bytes memory b
    ) public pure returns (AssertResult memory result) {
        result.passed = keccak256(a) == keccak256(b);
        if (!result.passed) {
            result.assertionError = string.concat(
                "AssertionError: ",
                string(a),
                " is not equal to ",
                string(b)
            );
        }
        result.returnedAsString = string(a);
        result.expectedAsString = string(b);
        result.methodName = "equal";
    }

    function equal(
        string memory a,
        string memory b
    ) public pure returns (AssertResult memory result) {
        result.passed = keccak256(bytes(a)) == keccak256(bytes(b));
        if (!result.passed) {
            result.assertionError = string.concat(
                "AssertionError: ",
                a,
                " is not equal to ",
                b
            );
        }
        result.returnedAsString = a;
        result.expectedAsString = b;
        result.methodName = "equal";
    }

    function equal(
        uint[] memory a,
        uint[] memory b
    ) public pure returns (AssertResult memory result) {
        result.passed = keccak256(abi.encode(a)) == keccak256(abi.encode(b));
        if (!result.passed) {
            result.assertionError = string.concat(
                "AssertionError: ",
                _arrToString(a),
                " is not equal to ",
                _arrToString(b)
            );
        }
        result.returnedAsString = _arrToString(a);
        result.expectedAsString = _arrToString(b);
        result.methodName = "equal";
    }

    function equal(
        address[] memory a,
        address[] memory b
    ) public pure returns (AssertResult memory result) {
        result.passed = keccak256(abi.encode(a)) == keccak256(abi.encode(b));
        if (!result.passed) {
            result.assertionError = string.concat(
                "AssertionError: ",
                _arrToString(a),
                " is not equal to ",
                _arrToString(b)
            );
        }
        result.returnedAsString = _arrToString(a);
        result.expectedAsString = _arrToString(b);
        result.methodName = "equal";
    }

    function equal(
        string[] memory a,
        string[] memory b
    ) public pure returns (AssertResult memory result) {
        result.passed = keccak256(abi.encode(a)) == keccak256(abi.encode(b));
        if (!result.passed) {
            result.assertionError = string.concat(
                "AssertionError: ",
                _arrToString(a),
                " is not equal to ",
                _arrToString(b)
            );
        }
        result.returnedAsString = _arrToString(a);
        result.expectedAsString = _arrToString(b);
        result.methodName = "equal";
    }

    // function notEqual(uint256 a, uint256 b) public returns (AssertResult memory result) {

    // }

    // function notEqual(int256 a, int256 b) public returns (AssertResult memory result) {

    // }

    // function notEqual(bool a, bool b) public returns (AssertResult memory result) {

    // }

    function notEqual(
        address a,
        address b
    ) public pure returns (AssertResult memory result) {
        result.passed = (a != b);
        string memory aString = Strings.toHexString(uint160(a), 20);
        if (!result.passed) {
            result.assertionError = string.concat(
                "AssertionError: ",
                " Both values are",
                aString
            );
        }
        result.returnedAsString = aString;
        result.expectedAsString = "";
        result.methodName = "equal";
    }

    // function notEqual(bytes32 a, bytes32 b) public returns (AssertResult memory result) {

    // }

    // function notEqual(string memory a, string memory b) public returns (AssertResult memory result) {

    // }

    // /*----------------- Greater than --------------------*/
    // function greaterThan(uint256 a, uint256 b) public returns (AssertResult memory result) {

    // }
    // function greaterThan(int256 a, int256 b) public returns (AssertResult memory result) {

    // }

    // function greaterThan(uint256 a, int256 b) public returns (AssertResult memory result) {

    //   }
    // }
    // function greaterThan(int256 a, uint256 b) public returns (AssertResult memory result) {

    // }
    // /*----------------- Less than --------------------*/
    // function lessThan(uint256 a, uint256 b) public returns (AssertResult memory result) {

    // }
    // function lessThan(int256 a, int256 b) public returns (AssertResult memory result) {

    // }

    // function lessThan(uint256 a, int256 b) public returns (AssertResult memory result) {

    // }
    // function lessThan(int256 a, uint256 b) public returns (AssertResult memory result) {

    // }
}
