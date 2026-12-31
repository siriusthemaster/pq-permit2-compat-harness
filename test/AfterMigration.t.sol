// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {MigrationBase} from "./utils/MigrationBase.sol";
import {Style, ModelEcrecover} from "../src/verifiers/SigCheck.sol";
import {PqAlg} from "../src/interfaces/IPqVerifier.sol";
import {PqDefaultAccount} from "../src/fixtures/PqDefaultAccount.sol";
import {MockPermit2} from "../src/mocks/MockPermit2.sol";

/// @author Sirius (@siriusthemaster)
/// @notice Permit matrix after migration of fixtures 1 to 3 to the PQ default account at the
///         same address, plus fixture 4 (native PQ default account), and the targeted cases.
contract AfterMigrationTest is MigrationBase {
    function test_afterMigrationMatrix() public {
        string memory table = string.concat(
            "| fixture | verifier style | permit type | auth method | result | gas |\n", "|---|---|---|---|---|---|\n"
        );
        string memory json;
        uint256 accepted;
        uint256 rows;
        for (uint256 fi; fi < 4; ++fi) {
            for (uint256 st; st < 3; ++st) {
                for (uint256 k; k < 4; ++k) {
                    for (uint256 m; m < 3; ++m) {
                        if (fi == NATIVE && AMethod(m) == AMethod.OldEcdsa) continue; // never had a key
                        uint256 snap = vm.snapshotState();
                        (bool ok, uint256 gasUsed) = _runAfter(Style(st), fi, Kind(k), AMethod(m));
                        vm.revertToState(snap);
                        string memory cell = string.concat(
                            _label(fi),
                            " | ",
                            _styleName(Style(st)),
                            " | ",
                            _kindName(Kind(k)),
                            " | ",
                            _aMethodName(AMethod(m))
                        );
                        assertEq(ok, _expectedAfter(Style(st), fi, Kind(k), AMethod(m)), cell);
                        if (ok) ++accepted;
                        ++rows;
                        json = _jappend(
                            json,
                            _jrow(
                                _label(fi),
                                _styleName(Style(st)),
                                _kindName(Kind(k)),
                                _aMethodName(AMethod(m)),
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
        }
        assertEq(rows, 132, "row count");
        assertEq(accepted, 36, "accepted cell count");
        vm.writeFile("docs/after-migration-table.md", table);
        _jwrite("docs/matrix/after-migration.json", json);
    }

    function test_migrationKeepsAddressBalanceAndApprovals() public {
        for (uint256 fi; fi < 3; ++fi) {
            address a = fixtures[fi].account;
            uint256 bal = envs[0].token.balanceOf(a);
            _migrate(a);
            assertEq(keccak256(a.code), keccak256(address(template).code), "PQ runtime at the same address");
            assertTrue(PqDefaultAccount(a).initialized());
            assertEq(PqDefaultAccount(a).alg(), PqAlg.LEAN, "leanSPHINCS by default");
            assertEq(envs[0].token.balanceOf(a), bal, "balance kept");
            assertEq(envs[0].token.allowance(a, address(envs[0].permit2)), type(uint256).max, "approval kept");
            assertTrue(registry.isEcdsaRetired(a), "ECDSA retired in the model");
        }
        assertFalse(registry.isEcdsaRetired(stealth), "unmigrated address untouched");
    }

    function test_initializeOnlyOnceAndOnlyByMigrator() public {
        address a = fixtures[0].account;
        vm.etch(a, address(template).code);
        bytes memory pk = mockPq.publicKey(PqAlg.LEAN, pqSecret[a]);
        vm.prank(attacker);
        vm.expectRevert(PqDefaultAccount.NotMigrator.selector);
        PqDefaultAccount(a).initialize(mockPq, pk, registry);
        PqDefaultAccount(a).initialize(mockPq, pk, registry);
        vm.expectRevert(PqDefaultAccount.AlreadyInitialized.selector);
        PqDefaultAccount(a).initialize(mockPq, pk, registry);
    }

    /// @dev The account holds no ECDSA key: no 65 byte ECDSA signature by any key, including the
    ///      old one, validates through its ERC-1271 path.
    function test_pqAccountHasNoEcdsaPath() public {
        for (uint256 fi; fi < 3; ++fi) {
            address a = fixtures[fi].account;
            bytes32 h = keccak256(abi.encode("any hash", fi));
            bytes memory oldSig = _ecdsa(fixtures[fi].key, h);
            _migrate(a);
            assertEq(PqDefaultAccount(a).isValidSignature(h, oldSig), bytes4(0xffffffff));
            assertEq(PqDefaultAccount(a).isValidSignature(h, _pq1271Sig(a, h)), bytes4(0x1626ba7e));
        }
    }

    // ------------------------------------------------------------------ old ECDSA permits

    /// @dev Same signature: accepted before migration, rejected after it in V (migration rule)
    ///      and M (ERC-1271 of the PQ account), for every kind and for fixtures 1 and 2.
    function test_oldEcdsaRejectedByMigrationRule() public {
        for (uint256 fi; fi < 2; ++fi) {
            for (uint256 st = 1; st < 3; ++st) {
                for (uint256 k; k < 4; ++k) {
                    Env storage e = envs[st];
                    address owner = fixtures[fi].account;
                    uint256 deadline = block.timestamp + 1 hours;
                    bytes32 digest = _digest(Kind(k), e, owner, AMOUNT, deadline, block.chainid);
                    bytes memory sig = _ecdsa(fixtures[fi].key, digest);

                    uint256 snap = vm.snapshotState();
                    (bool okBefore,) = _submit(Kind(k), e, owner, AMOUNT, deadline, sig);
                    vm.revertToState(snap);
                    assertTrue(okBefore, "accepted before migration");

                    snap = vm.snapshotState();
                    _migrate(owner);
                    (bool okAfter,) = _submit(Kind(k), e, owner, AMOUNT, deadline, sig);
                    vm.revertToState(snap);
                    assertFalse(okAfter, "rejected after migration");
                }
            }
        }
    }

    /// @dev L has no migration rule. A Permit2 permit signed before migration stays valid in L
    ///      until the migrated account burns the nonce (a PQ authorised transaction from the
    ///      account, modelled with prank), after which it is rejected.
    function test_oldEcdsaRejectedOnceNonceInvalidated_Legacy() public {
        Env storage e = envs[uint256(Style.Legacy)];
        for (uint256 fi; fi < 2; ++fi) {
            address owner = fixtures[fi].account;
            uint256 deadline = block.timestamp + 1 hours;
            bytes32 dSingle = _digest(Kind.Permit2Single, e, owner, AMOUNT, deadline, block.chainid);
            bytes32 dTransfer = _digest(Kind.Permit2Transfer, e, owner, AMOUNT, deadline, block.chainid);
            bytes memory sSingle = _ecdsa(fixtures[fi].key, dSingle);
            bytes memory sTransfer = _ecdsa(fixtures[fi].key, dTransfer);
            _migrate(owner);

            uint256 snap = vm.snapshotState();
            (bool ok,) = _submit(Kind.Permit2Single, e, owner, AMOUNT, deadline, sSingle);
            assertTrue(ok, "L still accepts the old PermitSingle while its nonce is open");
            vm.revertToState(snap);
            snap = vm.snapshotState();
            (ok,) = _submit(Kind.Permit2Transfer, e, owner, AMOUNT, deadline, sTransfer);
            assertTrue(ok, "L still accepts the old SignatureTransfer while its nonce is open");
            vm.revertToState(snap);

            vm.startPrank(owner);
            e.permit2.invalidateNonces(address(e.token), spender, 1);
            e.permit2.invalidateUnorderedNonces(0, 1);
            vm.stopPrank();

            (ok,) = _submit(Kind.Permit2Single, e, owner, AMOUNT, deadline, sSingle);
            assertFalse(ok, "PermitSingle rejected after invalidateNonces");
            (ok,) = _submit(Kind.Permit2Transfer, e, owner, AMOUNT, deadline, sTransfer);
            assertFalse(ok, "SignatureTransfer rejected after invalidateUnorderedNonces");
        }
    }

    /// @dev ERC-2612 has no nonce invalidation and an L token cannot check a PQ signature, so
    ///      an old ERC-2612 permit stays valid in L after migration until its deadline.
    function test_oldEcdsa2612_Legacy_endsOnlyAtDeadline() public {
        Env storage e = envs[uint256(Style.Legacy)];
        for (uint256 fi; fi < 2; ++fi) {
            address owner = fixtures[fi].account;
            uint256 deadline = block.timestamp + 1 hours;
            bytes32 digest = _digest(Kind.Erc2612, e, owner, AMOUNT, deadline, block.chainid);
            bytes memory sig = _ecdsa(fixtures[fi].key, digest);
            _migrate(owner);

            uint256 snap = vm.snapshotState();
            (bool ok,) = _submit(Kind.Erc2612, e, owner, AMOUNT, deadline, sig);
            assertTrue(ok, "L accepts the old 2612 permit before its deadline");
            vm.revertToState(snap);

            snap = vm.snapshotState();
            vm.warp(deadline + 1);
            (ok,) = _submit(Kind.Erc2612, e, owner, AMOUNT, deadline, sig);
            assertFalse(ok, "rejected after the deadline");
            vm.revertToState(snap);
        }
    }

    /// @dev A permit used before migration stays used after it, in every style and kind.
    function test_oldEcdsaConsumedBeforeMigrationStaysRejected() public {
        for (uint256 st; st < 3; ++st) {
            for (uint256 k; k < 4; ++k) {
                uint256 snap = vm.snapshotState();
                Env storage e = envs[st];
                address owner = fixtures[0].account;
                uint256 deadline = block.timestamp + 1 hours;
                bytes32 digest = _digest(Kind(k), e, owner, AMOUNT, deadline, block.chainid);
                bytes memory sig = _ecdsa(fixtures[0].key, digest);
                (bool ok,) = _submit(Kind(k), e, owner, AMOUNT, deadline, sig);
                assertTrue(ok, "first use before migration");
                _migrate(owner);
                (ok,) = _submit(Kind(k), e, owner, AMOUNT, deadline, sig);
                assertFalse(ok, "replay after migration");
                vm.revertToState(snap);
            }
        }
    }

    // ------------------------------------------------------------------ vouch scoping

    /// @dev A vouch for hash X (permit for AMOUNT) does not validate hash Y (AMOUNT + 1).
    function test_vouchForXDoesNotValidateY() public {
        Env storage e = envs[uint256(Style.Vouch)];
        for (uint256 fi; fi < 4; ++fi) {
            for (uint256 k; k < 4; ++k) {
                uint256 snap = vm.snapshotState();
                address owner = _account(fi);
                if (fi < 3) _migrate(owner);
                uint256 deadline = block.timestamp + 1 hours;
                bytes32 x = _digest(Kind(k), e, owner, AMOUNT, deadline, block.chainid);
                bytes32 y = _digest(Kind(k), e, owner, AMOUNT + 1, deadline, block.chainid);
                _pqVouch(owner, x);
                assertTrue(registry.isVouched(owner, x));
                assertFalse(registry.isVouched(owner, y));
                bytes memory dummy = ModelEcrecover.dummySignature(owner);
                (bool ok,) = _submit(Kind(k), e, owner, AMOUNT + 1, deadline, dummy);
                assertFalse(ok, "vouch for X validated Y");
                (ok,) = _submit(Kind(k), e, owner, AMOUNT, deadline, dummy);
                assertTrue(ok, "vouch for X validates X");
                vm.revertToState(snap);
            }
        }
    }

    /// @dev A vouch by account A for B's permit digest does not validate B, with the dummy
    ///      naming B or naming A.
    function test_vouchByADoesNotValidateB() public {
        Env storage e = envs[uint256(Style.Vouch)];
        address a = fixtures[0].account;
        address b = address(nativePq);
        _migrate(a);
        for (uint256 k; k < 4; ++k) {
            uint256 deadline = block.timestamp + 1 hours;
            bytes32 dB = _digest(Kind(k), e, b, AMOUNT, deadline, block.chainid);
            _pqVouch(a, dB);
            assertTrue(registry.isVouched(a, dB));
            (bool ok,) = _submit(Kind(k), e, b, AMOUNT, deadline, ModelEcrecover.dummySignature(b));
            assertFalse(ok, "A's vouch validated B (dummy names B)");
            (ok,) = _submit(Kind(k), e, b, AMOUNT, deadline, ModelEcrecover.dummySignature(a));
            assertFalse(ok, "A's vouch validated B (dummy names A)");
        }
    }

    /// @dev Two accounts with the SAME PQ key: a PQ signature or vouch authorisation made for A
    ///      does not work for B, because every message binds address(this).
    function test_samePqKeyNoCrossAccountReplay() public {
        address a = fixtures[0].account;
        address b = address(nativePq);
        pqSecret[a] = pqSecret[b];
        _migrate(a);
        assertEq(keccak256(PqDefaultAccount(a).pk()), keccak256(PqDefaultAccount(b).pk()), "same key");

        Env storage em = envs[uint256(Style.Mixed)];
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 dB = _digest(Kind.Permit2Transfer, em, b, AMOUNT, deadline, block.chainid);
        bytes memory sigForA = _pq1271Sig(a, dB); // A's binding over B's digest
        (bool ok,) = _submit(Kind.Permit2Transfer, em, b, AMOUNT, deadline, sigForA);
        assertFalse(ok, "A's PQ signature validated B in M");

        bytes32 dBv = _digest(Kind.Permit2Transfer, envs[uint256(Style.Vouch)], b, AMOUNT, deadline, block.chainid);
        bytes memory vouchAuthA = _pqSign(a, PqDefaultAccount(a).messageVouch(registry, dBv));
        vm.expectRevert(PqDefaultAccount.BadPqSignature.selector);
        PqDefaultAccount(b).vouch(registry, dBv, vouchAuthA);
    }

    /// @dev Without a vouch the dummy signature is rejected after migration everywhere.
    function test_dummyRejectedWithoutVouch() public {
        for (uint256 fi; fi < 3; ++fi) {
            _migrate(fixtures[fi].account);
        }
        uint256 n;
        for (uint256 fi; fi < 4; ++fi) {
            for (uint256 st; st < 3; ++st) {
                for (uint256 k; k < 4; ++k) {
                    address owner = _account(fi);
                    uint256 deadline = block.timestamp + 1 hours;
                    (bool ok,) =
                        _submit(Kind(k), envs[st], owner, AMOUNT, deadline, ModelEcrecover.dummySignature(owner));
                    assertFalse(ok, "dummy accepted without a vouch");
                    ++n;
                }
            }
        }
        assertEq(n, 48);
    }

    /// @dev A vouch needs a PQ signature by the account; garbage or a missing key fails.
    function test_vouchRequiresPqSignature() public {
        address a = fixtures[1].account;
        _migrate(a);
        bytes32 h = keccak256("h");
        vm.expectRevert(PqDefaultAccount.BadPqSignature.selector);
        PqDefaultAccount(a).vouch(registry, h, new bytes(PqAlg.sigLen(PqAlg.LEAN)));
        bytes memory sigOther = _pqSign(a, PqDefaultAccount(a).messageVouch(registry, keccak256("other")));
        vm.expectRevert(PqDefaultAccount.BadPqSignature.selector);
        PqDefaultAccount(a).vouch(registry, h, sigOther);
    }

    // ------------------------------------------------------------------ authenticator switch

    function test_setAuthenticatorToSlhDsaThenMlDsa() public {
        address a = fixtures[2].account;
        _migrate(a);
        bytes32 secretSlh = keccak256("pq.secret.slh");
        bytes32 secretMl = keccak256("pq.secret.ml");

        // Switch to SLH-DSA, authorised by the current leanSPHINCS key.
        bytes memory slhPk = mockPq.publicKey(PqAlg.SLH, secretSlh);
        bytes memory auth1 = _pqSign(a, PqDefaultAccount(a).messageSetAuth(PqAlg.SLH, slhPk));
        bytes32 h = keccak256("permit digest");
        bytes memory leanSig = _pq1271Sig(a, h);
        PqDefaultAccount(a).setAuthenticator(PqAlg.SLH, slhPk, auth1);
        assertEq(PqDefaultAccount(a).alg(), PqAlg.SLH);
        assertEq(PqDefaultAccount(a).configNonce(), 1);
        assertEq(PqDefaultAccount(a).isValidSignature(h, leanSig), bytes4(0xffffffff), "old lean sig dead");

        // Replaying the same switch authorisation fails (config nonce moved).
        vm.expectRevert(PqDefaultAccount.BadPqSignature.selector);
        PqDefaultAccount(a).setAuthenticator(PqAlg.SLH, slhPk, auth1);

        pqSecret[a] = secretSlh;
        assertTrue(_pqPermit(Kind.Permit2Transfer, Style.Mixed, a), "SLH-DSA permit accepted in M");

        // Switch to ML-DSA, authorised by SLH-DSA.
        bytes memory mlPk = mockPq.publicKey(PqAlg.ML, secretMl);
        bytes memory auth2 = _pqSign(a, PqDefaultAccount(a).messageSetAuth(PqAlg.ML, mlPk));
        PqDefaultAccount(a).setAuthenticator(PqAlg.ML, mlPk, auth2);
        assertEq(PqDefaultAccount(a).alg(), PqAlg.ML);
        pqSecret[a] = secretMl;
        assertTrue(_pqPermit(Kind.Erc2612Bytes, Style.Mixed, a), "ML-DSA permit accepted in M");
        assertFalse(_pqPermit(Kind.Erc2612Bytes, Style.Legacy, a), "L rejects the PQ account");
    }

    function test_setAuthenticatorRejectsBadInput() public {
        address a = address(nativePq);
        bytes memory slhPk = mockPq.publicKey(PqAlg.SLH, keccak256("x"));
        vm.expectRevert(abi.encodeWithSelector(PqDefaultAccount.BadAlgorithm.selector, uint8(3)));
        PqDefaultAccount(a).setAuthenticator(3, slhPk, "");
        vm.expectRevert(abi.encodeWithSelector(PqDefaultAccount.BadAlgorithm.selector, PqAlg.ML));
        PqDefaultAccount(a).setAuthenticator(PqAlg.ML, slhPk, "");
        // Signed by a different PQ key (attacker secret).
        bytes memory forged =
            mockPq.sign(PqAlg.LEAN, keccak256("attacker"), PqDefaultAccount(a).messageSetAuth(PqAlg.SLH, slhPk));
        vm.expectRevert(PqDefaultAccount.BadPqSignature.selector);
        PqDefaultAccount(a).setAuthenticator(PqAlg.SLH, slhPk, forged);
    }

    /// @dev PQ signatures through ERC-1271 inherit the usual permit protections.
    function test_pqPermitNegatives() public {
        Env storage e = envs[uint256(Style.Mixed)];
        address a = fixtures[0].account;
        _migrate(a);
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 d = _digest(Kind.Permit2Transfer, e, a, AMOUNT, deadline, block.chainid);
        bytes memory sig = _pq1271Sig(a, d);

        uint256 snap = vm.snapshotState();
        (bool ok,) = _submit(Kind.Permit2Transfer, e, a, AMOUNT + 1, deadline, sig);
        assertFalse(ok, "tampered amount");
        vm.revertToState(snap);

        snap = vm.snapshotState();
        vm.chainId(block.chainid + 1);
        (ok,) = _submit(Kind.Permit2Transfer, e, a, AMOUNT, deadline, sig);
        assertFalse(ok, "chain id change");
        vm.revertToState(snap);

        bytes memory attackerSig = mockPq.sign(PqAlg.LEAN, keccak256("attacker"), PqDefaultAccount(a).message1271(d));
        (ok,) = _submit(Kind.Permit2Transfer, e, a, AMOUNT, deadline, attackerSig);
        assertFalse(ok, "wrong PQ key");

        (ok,) = _submit(Kind.Permit2Transfer, e, a, AMOUNT, deadline, sig);
        assertTrue(ok, "valid");
        (ok,) = _submit(Kind.Permit2Transfer, e, a, AMOUNT, deadline, sig);
        assertFalse(ok, "replay");
        assertEq(MockPermit2(address(e.permit2)).nonceBitmap(a, 0) & 1, 1);
    }
}
