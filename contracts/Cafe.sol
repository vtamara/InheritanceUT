// SPDX-License-Identifier: UNLICENSED
// Cafe Version 0.2

/**
 * Cafe is a unit test framework designed to facilitate testing of contracts
 * built against a defined specification.  It awards an NFT pin if the tests
 * are passed.
 *
 * It works with Assert.sol to create a reasonably familiar system for writing
 * tests.
 */

pragma solidity ^0.8.23;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Counters.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

import "hardhat/console.sol";

import "./Assert.sol";

interface ITest {
    function execute(
        address _submissionAddress
    ) external returns (Cafe.TestResult memory);
}

interface IDeploy {
    function deploy(
        address _submissionAddress
    ) external returns (Cafe.TestResult memory, address);
}

abstract contract Cafe is ERC721, Ownable, ReentrancyGuard, Assert {
    error SoulboundToken();
    error NotActive();

    using Counters for Counters.Counter;
    Counters.Counter public tokenIds;

    mapping(address => bool) public owners;
    mapping(address => bool) submittedContracts;

    bool active = true;
    string AllTokenURI = "";

    event TestSuiteResult(
        address submission,
        bool passed,
        TestResult[] testResults
    );

    struct TestResult {
        string message;
        List.ARList assertResults;
    }

    ITest[] tests;

    /**
     * Used by unit tests to indicate they contain a factory
     * Returns the **address** of the contract deployed by the factory
     * and the test result, to validate deployment or alert to failure
     *
     */

    IDeploy deployer;

    function testContract(address _submissionAddress) public testIsActive {
        // Declare here to +1 length if there is a deployer
        TestResult[] memory testResults;
        uint i = 0;
        address testAddress = _submissionAddress;

        if (address(deployer) != address(0)) {
            testResults = new TestResult[](tests.length + 1);
            i++;
            // Use the address returned by the deployment for remaining tests
            (testResults[0], testAddress) = deployer.deploy(_submissionAddress);
        } else {
            testResults = new TestResult[](tests.length);
        }

        for (i; i < tests.length; i++) {
            testResults[i] = tests[i].execute(testAddress);
        }

        processResults(_submissionAddress, testResults);
    }

    /**
     * Check each assert in each test to see if any failed.
     *
     * Note:  The check is here instead of setting a `passed` bool in
     * `TestResult` to reduce the amount of code in each unit test.
     */
    function checkIfAllPassed(
        TestResult[] memory _testResults
    ) public pure returns (bool) {
        for (uint i = 0; i < _testResults.length; i++) {
            for (uint k = 0; k < _testResults[i].assertResults.num; k++) {
                if (!_testResults[i].assertResults.elements[k].passed) {
                    return false;
                }
            }
        }
        return true;
    }

    function processResults(
        address _submissionAddress,
        TestResult[] memory _testResults
    ) internal nonReentrant {
        bool passed = checkIfAllPassed(_testResults);

        emit TestSuiteResult(_submissionAddress, passed, _testResults);

        /**
         * Grant a soulbound NFT pin if:
         *  - This contract address has not been submitted before
         *  - The sender does not already own one of these pins
         *  - The contract submitted passes all unit tests
         */
        if (
            !submittedContracts[_submissionAddress] &&
            !owners[msg.sender] &&
            passed
        ) {
            tokenIds.increment();
            uint newId = tokenIds.current();
            owners[msg.sender] = true;
            _safeMint(msg.sender, newId);
        }

        submittedContracts[_submissionAddress] = true;
    }

    /**
     * Disallow transfers (Soulbound NFT)
     */
    function _beforeTokenTransfer(
        address _from,
        address,
        uint,
        uint
    ) internal pure override {
        if (_from != address(0)) {
            revert SoulboundToken();
        }
    }

    function setActive(bool _setActiveTo) public onlyOwner {
        active = _setActiveTo;
    }

    function setTokenURI(string memory _tokenURI) public onlyOwner {
        AllTokenURI = _tokenURI;
    }

    function tokenURI(uint256) public view override returns (string memory) {
        return AllTokenURI;
    }

    modifier testIsActive() {
        if (!active) {
            revert NotActive();
        }
        _;
    }
}
