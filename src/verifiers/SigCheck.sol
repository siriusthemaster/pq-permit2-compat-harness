// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC1271} from "../interfaces/IERC1271.sol";
import {VouchRegistry} from "./VouchRegistry.sol";

/// @notice The three verifier styles the harness compares.
/// L: Legacy, ECRECOVER always.
/// M: Mixed, ECRECOVER if the signer has no code, else ERC-1271 isValidSignature.
/// V: Vouch, the legacy ECRECOVER always code path running against the LOCAL MODEL of
///    the proposed vouching ECRECOVER (see ModelEcrecover). Not deployed on any chain.
enum Style {
    Legacy,
    Mixed,
    Vouch
}

/// @title ModelEcrecover (LOCAL MODEL, NOT DEPLOYED ON ANY CHAIN)
/// @author Sirius (@siriusthemaster)
/// @notice Models ECRECOVER with the proposed vouching extension.
///         Dummy signature shape: v = 0, s = 0, r = signer address left padded to 32 bytes.
///         v = 0 is never valid for the real precompile (it needs 27 or 28), so the dummy
///         can never collide with a real ECDSA signature. If the registry says the signer
///         vouched for exactly this hash, the model returns the signer, otherwise address(0).
///         Every other input goes to the real ECRECOVER. Migration rule (D-413): if the real
///         ECRECOVER result is an address that retired its ECDSA path, the model returns
///         address(0).
library ModelEcrecover {
    function recover(VouchRegistry registry, bytes32 hash, uint8 v, bytes32 r, bytes32 s)
        internal
        view
        returns (address)
    {
        if (v == 0 && s == bytes32(0)) {
            if (uint256(r) >> 160 != 0) return address(0);
            address signer = address(uint160(uint256(r)));
            if (signer != address(0) && registry.isVouched(signer, hash)) return signer;
            return address(0);
        }
        address recovered = ecrecover(hash, v, r, s);
        if (recovered != address(0) && registry.isEcdsaRetired(recovered)) return address(0);
        return recovered;
    }

    /// @notice The fixed dummy signature for `signer` in 65 byte r || s || v layout.
    function dummySignature(address signer) internal pure returns (bytes memory) {
        return abi.encodePacked(bytes32(uint256(uint160(signer))), bytes32(0), uint8(0));
    }
}

/// @title SigCheck
/// @author Sirius (@siriusthemaster)
/// @notice Signature check shared by the mock Permit2 and the mock ERC-2612 token.
library SigCheck {
    bytes4 internal constant ERC1271_MAGIC = 0x1626ba7e;

    function isValid(Style style, VouchRegistry registry, address signer, bytes32 hash, bytes memory sig)
        internal
        view
        returns (bool)
    {
        if (signer == address(0)) return false;
        if (style == Style.Mixed && signer.code.length != 0) {
            (bool ok, bytes memory ret) = signer.staticcall(abi.encodeCall(IERC1271.isValidSignature, (hash, sig)));
            return ok && ret.length >= 32 && abi.decode(ret, (bytes4)) == ERC1271_MAGIC;
        }
        if (sig.length != 65) return false;
        (bytes32 r, bytes32 s, uint8 v) = split(sig);
        address recovered =
            style == Style.Vouch ? ModelEcrecover.recover(registry, hash, v, r, s) : ecrecover(hash, v, r, s);
        return recovered != address(0) && recovered == signer;
    }

    function split(bytes memory sig) internal pure returns (bytes32 r, bytes32 s, uint8 v) {
        assembly ("memory-safe") {
            r := mload(add(sig, 0x20))
            s := mload(add(sig, 0x40))
            v := byte(0, mload(add(sig, 0x60)))
        }
    }
}
