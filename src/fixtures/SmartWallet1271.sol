// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC1271} from "../interfaces/IERC1271.sol";
import {VouchRegistry} from "../verifiers/VouchRegistry.sol";

/// @title SmartWallet1271 (fixture 3)
/// @author Sirius (@siriusthemaster)
/// @notice ERC-1271 smart contract wallet fixture with a single ECDSA owner key.
///         isValidSignature accepts a 65 byte ECDSA signature by the owner over the hash.
///         The owner can make the wallet vouch for a hash in the local VouchRegistry model.
///         Test fixture only: it signs the raw hash with no ERC-7739 style rewrapping.
contract SmartWallet1271 is IERC1271 {
    error NotOwner();

    address public immutable owner;

    constructor(address owner_) {
        owner = owner_;
    }

    function isValidSignature(bytes32 hash, bytes calldata signature) external view returns (bytes4) {
        if (signature.length != 65) return 0xffffffff;
        bytes32 r = bytes32(signature[0:32]);
        bytes32 s = bytes32(signature[32:64]);
        uint8 v = uint8(signature[64]);
        address recovered = ecrecover(hash, v, r, s);
        return recovered != address(0) && recovered == owner ? IERC1271.isValidSignature.selector : bytes4(0xffffffff);
    }

    function vouch(VouchRegistry registry, bytes32 hash) external {
        if (msg.sender != owner) revert NotOwner();
        registry.vouch(hash);
    }
}
