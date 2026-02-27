// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {MultiSigFactory} from "../src/MultiSigFactory.sol";
import {MultiSigWallet} from "../src/MultiSigWallet.sol";

contract MultiSigFactoryTest is Test {
    MultiSigFactory public factory;

    address internal owner1 = address(0x1);
    address internal owner2 = address(0x2);
    address internal owner3 = address(0x3);

    function setUp() public {
        factory = new MultiSigFactory();
    }

    function test_CreateMultiSigDeploysWalletAndTracksCreator() public {
        address[] memory owners = new address[](3);
        owners[0] = owner1;
        owners[1] = owner2;
        owners[2] = owner3;

        address creator = address(0xABCD);
        vm.prank(creator);
        address walletAddress = factory.createMultiSig(owners, 2);

        assertEq(factory.getAllWalletsCount(), 1);
        assertEq(factory.getWalletsByCreatorCount(creator), 1);
        assertEq(factory.getWalletsByCreator(creator)[0], walletAddress);
        assertEq(factory.getAllWallets()[0], walletAddress);
    }

    function test_CreatedWalletUsesExpectedConfig() public {
        address[] memory owners = new address[](2);
        owners[0] = owner1;
        owners[1] = owner2;

        address walletAddress = factory.createMultiSig(owners, 2);
        MultiSigWallet wallet = MultiSigWallet(payable(walletAddress));

        assertEq(wallet.required(), 2);
        assertTrue(wallet.isOwner(owner1));
        assertTrue(wallet.isOwner(owner2));
        assertEq(wallet.getOwners().length, 2);
    }

    function test_MultipleCreatorsHaveIsolatedWalletLists() public {
        address[] memory ownersA = new address[](2);
        ownersA[0] = owner1;
        ownersA[1] = owner2;

        address[] memory ownersB = new address[](2);
        ownersB[0] = owner2;
        ownersB[1] = owner3;

        address creatorA = address(0xAA);
        address creatorB = address(0xBB);

        vm.startPrank(creatorA);
        factory.createMultiSig(ownersA, 2);
        factory.createMultiSig(ownersB, 1);
        vm.stopPrank();

        vm.prank(creatorB);
        factory.createMultiSig(ownersA, 1);

        assertEq(factory.getAllWalletsCount(), 3);
        assertEq(factory.getWalletsByCreatorCount(creatorA), 2);
        assertEq(factory.getWalletsByCreatorCount(creatorB), 1);
    }
}
