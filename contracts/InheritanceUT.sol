// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.23;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

import "hardhat/console.sol";

import "./Cafe.sol";
import "./Assert.sol";

using List for List.ARList;

interface IEmployee {
    function idNumber() external returns (uint);

    function managerId() external returns (uint);
}

interface ISalaried is IEmployee {
    function annualSalary() external returns (uint);
}

interface IHourly is IEmployee {
    function hourlyRate() external returns (uint);
}

interface ISalesPerson is IHourly {}

interface IEngineeringManager is ISalaried {}

interface IInheritanceSubmission {
    function salesPerson() external returns (address);

    function engineeringManager() external returns (address);
}

library Caller {
    // @dev return result and call error bool flag
    function callHourlyRate(IHourly _submission) internal returns (uint, bool) {
        try _submission.hourlyRate() returns (uint result) {
            return (result, false);
        } catch {
            console.log("Problema");
            return (0, true);
        }
    }

    // @dev return result and call error bool flag
    function callIdNumber(IEmployee _submission) internal returns (uint, bool) {
        try _submission.idNumber() returns (uint result) {
            return (result, false);
        } catch {
            return (0, true);
        }
    }

    // @dev return result and call error bool flag
    function callManagerId(
        IEmployee _submission
    ) internal returns (uint, bool) {
        try _submission.managerId() returns (uint result) {
            return (result, false);
        } catch {
            return (0, true);
        }
    }

    // @dev return result and call error bool flag
    function callSalary(ISalaried _submission) internal returns (uint, bool) {
        try _submission.annualSalary() returns (uint result) {
            return (result, false);
        } catch {
            return (0, true);
        }
    }
}

contract TestSalesPersonHourlyRate is ITest, Assert {
    function execute(
        address _submissionAddress
    ) external override returns (Cafe.TestResult memory testResult) {
        address salesPersonAddress = IInheritanceSubmission(_submissionAddress)
            .salesPerson();

        ISalesPerson submission = ISalesPerson(salesPersonAddress);
        testResult.assertResults.create();
        testResult.message = "Should have correct hourly rate for sales person";

        uint expectedHourlyRate = 20;

        (uint resHourlyRate, bool callErrorHourlyRate) = Caller.callHourlyRate(
            submission
        );

        if (callErrorHourlyRate) {
            testResult.assertResults.push(
                Assert.AssertResult(
                    false,
                    "Call to inheritance failed",
                    "",
                    "",
                    ""
                )
            );
        } else {
            testResult.assertResults.push(
                Assert.equal(resHourlyRate, expectedHourlyRate)
            );
        }

        return testResult;
    }
}

contract TestSalesPersonIdNumber is ITest, Assert {
    function execute(
        address _submissionAddress
    ) external override returns (Cafe.TestResult memory testResult) {
        address salesPersonAddress = IInheritanceSubmission(_submissionAddress)
            .salesPerson();
        ISalesPerson submission = ISalesPerson(salesPersonAddress);

        testResult.assertResults.create();
        testResult.message = "Sales person should have correct id number";

        uint expectedIdNumber = 55555;

        (uint resIdNumber, bool callErrorIdNumber) = Caller.callIdNumber(
            submission
        );

        if (callErrorIdNumber) {
            testResult.assertResults.push(
                Assert.AssertResult(
                    false,
                    "Call to inheritance failed",
                    "",
                    "",
                    ""
                )
            );
        } else {
            testResult.assertResults.push(
                Assert.equal(resIdNumber, expectedIdNumber)
            );
        }

        return testResult;
    }
}

contract TestEngineeringManagerAnnualSalary is ITest, Assert {
    function execute(
        address _submissionAddress
    ) external override returns (Cafe.TestResult memory testResult) {
        address engineeringManagerAddress = IInheritanceSubmission(
            _submissionAddress
        ).engineeringManager();

        IEngineeringManager submission = IEngineeringManager(
            engineeringManagerAddress
        );
        testResult.assertResults.create();
        testResult
            .message = "Engineering manager should have correct annual salary";

        uint expectedAnnualSalary = 200_000;

        (uint resAnnualSalary, bool callErrorSalary) = Caller.callSalary(
            submission
        );

        if (callErrorSalary) {
            testResult.assertResults.push(
                Assert.AssertResult(
                    false,
                    "Call to inheritance failed",
                    "",
                    "",
                    ""
                )
            );
        } else {
            testResult.assertResults.push(
                Assert.equal(resAnnualSalary, expectedAnnualSalary)
            );
        }

        return testResult;
    }
}

contract TestEngineeringManagerManagerId is ITest, Assert {
    function execute(
        address _submissionAddress
    ) external override returns (Cafe.TestResult memory testResult) {
        address engineeringManagerAddress = IInheritanceSubmission(
            _submissionAddress
        ).engineeringManager();

        IEngineeringManager submission = IEngineeringManager(
            engineeringManagerAddress
        );
        testResult.assertResults.create();
        testResult
            .message = "Engineering manager should have correct manager id";

        uint expectedManagerId = 11111;

        (uint resManagedId, bool callErrorManagedId) = Caller.callManagerId(
            submission
        );

        if (callErrorManagedId) {
            testResult.assertResults.push(
                Assert.AssertResult(
                    false,
                    "Call to inheritance failed",
                    "",
                    "",
                    ""
                )
            );
        } else {
            testResult.assertResults.push(
                Assert.equal(resManagedId, expectedManagerId)
            );
        }

        return testResult;
    }
}

contract InheritanceUT is Cafe {
    constructor() ERC721("Inheritance", "SCDI") {
        tests.push(new TestSalesPersonHourlyRate());
        tests.push(new TestSalesPersonIdNumber());
        tests.push(new TestEngineeringManagerAnnualSalary());
        tests.push(new TestEngineeringManagerManagerId());
    }
}
