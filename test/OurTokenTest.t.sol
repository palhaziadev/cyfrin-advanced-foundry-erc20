//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {OurToken} from "../src/OurToken.sol";
import {DeployOurToken} from "../script/DeployOurToken.s.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract OurTokenTest is Test {
    OurToken public ourToken;
    DeployOurToken public deployer;
    uint256 public constant INITIAL_SUPPLY = 1000 ether;
    uint256 public constant STARTING_BALANCE = 1000 ether;

    address bob = makeAddr("bob");
    address alice = makeAddr("alice");

    function setUp() public {
        deployer = new DeployOurToken();
        ourToken = deployer.run();

        vm.prank(msg.sender);
        ourToken.transfer(bob, STARTING_BALANCE);
    }

    // ==================== Basic Balance Tests ====================
    function testBobBalance() public {
        uint256 bobBalance = ourToken.balanceOf(bob);
        assertEq(
            bobBalance,
            STARTING_BALANCE,
            "Bob should have the starting balance"
        );
    }

    function testTotalSupply() public {
        assertEq(
            ourToken.totalSupply(),
            INITIAL_SUPPLY,
            "Total supply should be INITIAL_SUPPLY"
        );
    }

    // ==================== Transfer Tests ====================
    function testTransferSuccess() public {
        uint256 transferAmount = 100 ether;

        vm.prank(bob);
        ourToken.transfer(alice, transferAmount);

        assertEq(ourToken.balanceOf(alice), transferAmount);
        assertEq(ourToken.balanceOf(bob), STARTING_BALANCE - transferAmount);
    }

    function testTransferEmitsEvent() public {
        uint256 transferAmount = 100 ether;

        vm.prank(bob);
        vm.expectEmit(true, true, false, true);
        emit IERC20.Transfer(bob, alice, transferAmount);
        ourToken.transfer(alice, transferAmount);
    }

    function testTransferInsufficientBalance() public {
        uint256 tooMuchAmount = STARTING_BALANCE + 1;

        vm.prank(bob);
        vm.expectRevert();
        ourToken.transfer(alice, tooMuchAmount);
    }

    function testTransferToZeroAddress() public {
        uint256 transferAmount = 100 ether;

        vm.prank(bob);
        vm.expectRevert();
        ourToken.transfer(address(0), transferAmount);
    }

    // ==================== Allowance & TransferFrom Tests ====================
    function testAllowanceWorks() public {
        uint256 initialAllowance = 500 ether;

        vm.prank(bob);
        ourToken.approve(alice, initialAllowance);

        uint256 transferAmount = 500 ether;

        vm.prank(alice);
        ourToken.transferFrom(bob, alice, transferAmount);

        assertEq(ourToken.balanceOf(alice), transferAmount);
        assertEq(ourToken.balanceOf(bob), STARTING_BALANCE - transferAmount);
    }

    function testAllowanceIsTracked() public {
        uint256 approvalAmount = 300 ether;

        vm.prank(bob);
        ourToken.approve(alice, approvalAmount);

        assertEq(ourToken.allowance(bob, alice), approvalAmount);
    }

    function testTransferFromInsufficientAllowance() public {
        uint256 approvalAmount = 100 ether;
        uint256 transferAmount = 200 ether;

        vm.prank(bob);
        ourToken.approve(alice, approvalAmount);

        vm.prank(alice);
        vm.expectRevert();
        ourToken.transferFrom(bob, alice, transferAmount);
    }

    function testTransferFromDecreasesAllowance() public {
        uint256 initialAllowance = 500 ether;
        uint256 transferAmount = 200 ether;

        vm.prank(bob);
        ourToken.approve(alice, initialAllowance);

        vm.prank(alice);
        ourToken.transferFrom(bob, alice, transferAmount);

        assertEq(
            ourToken.allowance(bob, alice),
            initialAllowance - transferAmount
        );
    }

    function testTransferFromEmitsEvent() public {
        uint256 approvalAmount = 300 ether;
        uint256 transferAmount = 300 ether;

        vm.prank(bob);
        ourToken.approve(alice, approvalAmount);

        vm.prank(alice);
        vm.expectEmit(true, true, false, true);
        emit IERC20.Transfer(bob, alice, transferAmount);
        ourToken.transferFrom(bob, alice, transferAmount);
    }

    // ==================== Token Metadata Tests ====================
    function testTokenName() public {
        assertEq(ourToken.name(), "OurToken");
    }

    function testTokenSymbol() public {
        assertEq(ourToken.symbol(), "OT");
    }

    function testTokenDecimals() public {
        assertEq(ourToken.decimals(), 18);
    }

    // ==================== Edge Cases ====================
    function testZeroTransfer() public {
        vm.prank(bob);
        ourToken.transfer(alice, 0);

        assertEq(ourToken.balanceOf(alice), 0);
        assertEq(ourToken.balanceOf(bob), STARTING_BALANCE);
    }

    function testZeroApproval() public {
        vm.prank(bob);
        ourToken.approve(alice, 0);

        assertEq(ourToken.allowance(bob, alice), 0);
    }

    function testApproveOverwritesPreviousAllowance() public {
        uint256 firstApproval = 100 ether;
        uint256 secondApproval = 200 ether;

        vm.prank(bob);
        ourToken.approve(alice, firstApproval);

        vm.prank(bob);
        ourToken.approve(alice, secondApproval);

        assertEq(ourToken.allowance(bob, alice), secondApproval);
    }

    function testMultipleTransfers() public {
        uint256 transferAmount = 100 ether;

        vm.prank(bob);
        ourToken.transfer(alice, transferAmount);

        vm.prank(bob);
        ourToken.transfer(alice, transferAmount);

        assertEq(ourToken.balanceOf(alice), 2 * transferAmount);
        assertEq(
            ourToken.balanceOf(bob),
            STARTING_BALANCE - 2 * transferAmount
        );
    }
}
