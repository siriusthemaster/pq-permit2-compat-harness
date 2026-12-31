// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title VouchRegistry (LOCAL MODEL, NOT DEPLOYED ON ANY CHAIN)
/// @author Sirius (@siriusthemaster)
/// @notice Local model of the proposed ECRECOVER vouching path: an account with code
///         records that it vouches for a hash, and the modelled ECRECOVER then accepts a
///         fixed shape dummy signature for that (signer, hash) pair. This is a harness
///         model of a proposal. It is not a precompile, not an EIP implementation and it
///         does not exist on any network.
contract VouchRegistry {
    error VouchRequiresCode(address account);

    event Vouched(address indexed account, bytes32 indexed hash);

    mapping(address account => mapping(bytes32 hash => bool)) public isVouched;

    /// @notice Vouch for `hash` as msg.sender. Only accounts with code (smart contract
    ///         wallets and EIP-7702 delegated EOAs) can vouch, matching the proposal that
    ///         a smart contract vouches for a hash.
    function vouch(bytes32 hash) external {
        if (msg.sender.code.length == 0) revert VouchRequiresCode(msg.sender);
        isVouched[msg.sender][hash] = true;
        emit Vouched(msg.sender, hash);
    }
}
