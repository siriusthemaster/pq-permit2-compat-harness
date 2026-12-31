// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Style} from "../../src/verifiers/SigCheck.sol";
import {VouchRegistry} from "../../src/verifiers/VouchRegistry.sol";
import {SmartWallet1271} from "../../src/fixtures/SmartWallet1271.sol";
import {SigCheckProbe} from "../utils/SigCheckProbe.sol";

/// @author Sirius (@siriusthemaster)
/// @notice Halmos checks (D-414) for the ECRECOVER based styles L and V over a symbolic
///         digest, signer, signature (v, r, s) and one symbolic vouch (account with code,
///         hash). ECRECOVER is uninterpreted in Halmos, so the result holds for any
///         ECRECOVER behaviour, not just secp256k1. Style M calls an arbitrary contract and is
///         covered by the fuzz in test/Fuzz.t.sol instead. Run with
///         `halmos --contract SigCheckSymbolicTest`. Forge skips `check_` functions. No forge-std base here, so Halmos needs
///         only the prank cheatcode.
interface IHevm {
    function prank(address) external;
}

contract SigCheckSymbolicTest {
    IHevm internal constant vm = IHevm(address(uint160(uint256(keccak256("hevm cheat code")))));
    VouchRegistry internal registry;
    SigCheckProbe internal probe;
    SmartWallet1271 internal voucher;
    address internal constant OWNER = address(0xA11CE);

    function setUp() public {
        registry = new VouchRegistry();
        probe = new SigCheckProbe();
        voucher = new SmartWallet1271(OWNER);
    }

    /// @notice L accepts only when the real ECRECOVER returns the signer.
    function check_legacyNeedsEcdsa(address signer, bytes32 hash, uint8 v, bytes32 r, bytes32 s, bytes32 vh) public {
        vm.prank(OWNER);
        voucher.vouch(registry, vh);
        bool ok = probe.isValid(Style.Legacy, registry, signer, hash, abi.encodePacked(r, s, v));
        if (ok) assert(signer != address(0) && ecrecover(hash, v, r, s) == signer);
    }

    /// @notice V accepts only for a real ECDSA signature by a non retired signer, or for the
    ///         dummy signature naming an account that vouched for exactly this hash.
    function check_vouchNeedsEcdsaOrExactVouch(address signer, bytes32 hash, uint8 v, bytes32 r, bytes32 s, bytes32 vh)
        public
    {
        vm.prank(OWNER);
        voucher.vouch(registry, vh);
        bool ok = probe.isValid(Style.Vouch, registry, signer, hash, abi.encodePacked(r, s, v));
        if (ok) {
            assert(signer != address(0));
            assert(ecrecover(hash, v, r, s) == signer || (signer == address(voucher) && hash == vh));
        }
    }
}
