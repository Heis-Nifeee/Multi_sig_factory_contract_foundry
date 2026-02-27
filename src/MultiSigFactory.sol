// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import {MultiSigWallet} from "./MultiSigWallet.sol";

contract MultiSigFactory {
    address[] public allWallets;
    mapping(address => address[]) public walletsByCreator;

    event WalletCreated(
        address indexed creator,
        address indexed wallet,
        address[] owners,
        uint256 required
    );

    function createMultiSig(
        address[] calldata owners,
        uint256 required
    ) external returns (address walletAddress) {
        MultiSigWallet wallet = new MultiSigWallet(owners, required);
        walletAddress = address(wallet);

        allWallets.push(walletAddress);
        walletsByCreator[msg.sender].push(walletAddress);

        emit WalletCreated(msg.sender, walletAddress, owners, required);
    }

    function getAllWallets() external view returns (address[] memory) {
        return allWallets;
    }

    function getWalletsByCreator(
        address creator
    ) external view returns (address[] memory) {
        return walletsByCreator[creator];
    }

    function getAllWalletsCount() external view returns (uint256) {
        return allWallets.length;
    }

    function getWalletsByCreatorCount(
        address creator
    ) external view returns (uint256) {
        return walletsByCreator[creator].length;
    }
}
