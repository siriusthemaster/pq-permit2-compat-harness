// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC1271} from "../interfaces/IERC1271.sol";
import {VouchRegistry} from "../verifiers/VouchRegistry.sol";

/// @title Delegate7702 (delegation target for fixture 2)
/// @author Sirius (@siriusthemaster)
/// @notice Delegation target for an EIP-7702 delegated EOA. Under delegation address(this)
///         is the EOA, so isValidSignature accepts an ECDSA signature by the EOA key itself.
///         Only the EOA (msg.sender == address(this)) can make the account vouch.
contract Delegate7702 is IERC1271 {
    error NotSelf();

    function isValidSignature(bytes32 hash, bytes calldata signature) external view returns (bytes4) {
        if (signature.length != 65) return 0xffffffff;
        bytes32 r = bytes32(signature[0:32]);
        bytes32 s = bytes32(signature[32:64]);
        uint8 v = uint8(signature[64]);
        address recovered = ecrecover(hash, v, r, s);
        return
            recovered != address(0) && recovered == address(this)
                ? IERC1271.isValidSignature.selector
                : bytes4(0xffffffff);
    }

    function vouch(VouchRegistry registry, bytes32 hash) external {
        if (msg.sender != address(this)) revert NotSelf();
        registry.vouch(hash);
    }

    function ping() external pure returns (bool) {
        return true;
    }
}
