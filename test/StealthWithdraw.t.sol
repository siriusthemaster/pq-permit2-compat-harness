// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {MigrationBase} from "./utils/MigrationBase.sol";
import {Style} from "../src/verifiers/SigCheck.sol";
import {StealthWithdrawRelayer} from "../src/relayer/StealthWithdrawRelayer.sol";

/// @author Sirius (@siriusthemaster)
/// @notice Relayed stealth withdrawal: a stealth account pays a withdrawal through a relayer,
///         authorised by a Permit2 SignatureTransfer (with witness) or an ERC-2612 permit, before
///         and after migration of the stealth address to a PQ default account, for L, M and V.
contract StealthWithdrawTest is MigrationBase {
    function test_stealthWithdrawMatrix() public {
        string memory table = string.concat(
            "| phase | auth method | verifier style | permit type | result | gas |\n", "|---|---|---|---|---|---|\n"
        );
        string memory json;
        uint256 accepted;
        for (uint256 p; p < 4; ++p) {
            for (uint256 st; st < 3; ++st) {
                for (uint256 k; k < 3; ++k) {
                    uint256 snap = vm.snapshotState();
                    uint256 recBefore = envs[st].token.balanceOf(recipient);
                    (bool ok, uint256 gasUsed) = _runStealth(Style(st), SKind(k), SPhase(p));
                    string memory cell = string.concat(
                        _sPhaseName(SPhase(p)), " | ", _styleName(Style(st)), " | ", _sKindName(SKind(k))
                    );
                    assertEq(ok, _expectedStealth(Style(st), SKind(k), SPhase(p)), cell);
                    if (ok) {
                        ++accepted;
                        assertEq(envs[st].token.balanceOf(recipient), recBefore + AMOUNT, "recipient paid");
                        assertEq(envs[st].token.balanceOf(relayerOp), FEE, "relayer fee paid");
                        assertEq(envs[st].token.balanceOf(stealth), START_BALANCE - AMOUNT - FEE, "stealth debited");
                    } else {
                        assertEq(envs[st].token.balanceOf(stealth), START_BALANCE, "no funds moved");
                    }
                    vm.revertToState(snap);
                    json = _jappend(
                        json,
                        _jrow(
                            p == 0 ? "before" : "after",
                            _sAuthName(SPhase(p)),
                            _styleName(Style(st)),
                            _sKindName(SKind(k)),
                            ok,
                            gasUsed
                        )
                    );
                    table = string.concat(
                        table,
                        "| ",
                        cell,
                        " | ",
                        ok ? "accepted" : "rejected",
                        " | ",
                        ok ? vm.toString(gasUsed) : "n/a",
                        " |\n"
                    );
                }
            }
        }
        // before: 9 of 9; after old ECDSA: L only (3); PQ 1271: M without v,r,s (2); vouch: V (3)
        assertEq(accepted, 17, "accepted cell count");
        vm.writeFile("docs/stealth-withdraw-table.md", table);
        _jwrite("docs/matrix/stealth-withdraw.json", json);
    }

    /// @dev The Permit2 witness binds recipient, amount, fee and feeTo: a relayer that changes
    ///      any of them is rejected, before and after migration.
    function test_permit2WitnessBindsWithdrawalTerms() public {
        for (uint256 p; p < 4; ++p) {
            Style st = p == uint256(SPhase.AfterPq1271)
                ? Style.Mixed
                : p == uint256(SPhase.AfterPqVouch) ? Style.Vouch : Style.Legacy;
            for (uint256 field; field < 4; ++field) {
                uint256 snap = vm.snapshotState();
                StealthWithdrawRelayer.Withdrawal memory w = _withdrawal();
                uint256 deadline = block.timestamp + 1 hours;
                bytes32 digest = _stealthDigest(SKind.Permit2Witness, st, w, deadline);
                bytes memory sig = _authStealth(SPhase(p), digest);
                StealthWithdrawRelayer.Withdrawal memory bad = _withdrawal(); // fresh copy, not an alias
                if (field == 0) bad.recipient = attacker;
                if (field == 1) bad.amount = AMOUNT + 1;
                if (field == 2) bad.fee = FEE + 1;
                if (field == 3) bad.feeTo = attacker;
                (bool ok,) = _stealthSubmit(SKind.Permit2Witness, st, bad, deadline, sig);
                assertFalse(ok, "changed withdrawal term accepted");
                (ok,) = _stealthSubmit(SKind.Permit2Witness, st, w, deadline, sig);
                assertTrue(ok, "signed terms accepted");
                (ok,) = _stealthSubmit(SKind.Permit2Witness, st, w, deadline, sig);
                assertFalse(ok, "replay rejected");
                vm.revertToState(snap);
            }
        }
    }

    /// @dev ERC-2612 binds only spender, value and deadline. The split between recipient and
    ///      fee is not signed, so this path trusts whoever submits it. Recorded as a property
    ///      of the 2612 path, not hidden: the same signature pays a different recipient.
    function test_erc2612PathDoesNotBindRecipient() public {
        Style st = Style.Legacy;
        StealthWithdrawRelayer.Withdrawal memory w = _withdrawal();
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory sig = _ecdsa(stealthKey, _stealthDigest(SKind.Erc2612, st, w, deadline));
        StealthWithdrawRelayer.Withdrawal memory other = _withdrawal();
        other.recipient = attacker;
        (bool ok,) = _stealthSubmit(SKind.Erc2612, st, other, deadline, sig);
        assertTrue(ok, "2612 signature does not cover the recipient");
        assertEq(envs[uint256(st)].token.balanceOf(attacker), AMOUNT);
    }

    /// @dev After migration, a stealth ECDSA withdrawal signed before migration: L still pays it
    ///      while the Permit2 nonce is open, and rejects it once the account burns that nonce.
    function test_stealthOldEcdsaRejectedOnceNonceInvalidated_Legacy() public {
        Style st = Style.Legacy;
        StealthWithdrawRelayer.Withdrawal memory w = _withdrawal();
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory sig = _ecdsa(stealthKey, _stealthDigest(SKind.Permit2Witness, st, w, deadline));
        _migrate(stealth);
        vm.prank(stealth);
        envs[uint256(st)].permit2.invalidateUnorderedNonces(0, 1);
        (bool ok,) = _stealthSubmit(SKind.Permit2Witness, st, w, deadline, sig);
        assertFalse(ok, "old stealth withdrawal rejected after nonce burn");
    }

    function _authStealth(SPhase p, bytes32 digest) internal returns (bytes memory sig) {
        if (p == SPhase.BeforeEcdsa || p == SPhase.AfterOldEcdsa) sig = _ecdsa(stealthKey, digest);
        if (p != SPhase.BeforeEcdsa) _migrate(stealth);
        if (p == SPhase.AfterPq1271) sig = _pq1271Sig(stealth, digest);
        if (p == SPhase.AfterPqVouch) {
            _pqVouch(stealth, digest);
            sig = abi.encodePacked(bytes32(uint256(uint160(stealth))), bytes32(0), uint8(0));
        }
    }
}
