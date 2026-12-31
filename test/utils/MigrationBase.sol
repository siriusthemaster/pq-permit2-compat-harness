// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {HarnessBase} from "./HarnessBase.sol";
import {Style, ModelEcrecover} from "../../src/verifiers/SigCheck.sol";
import {PqAlg} from "../../src/interfaces/IPqVerifier.sol";
import {MockPqVerifier} from "../../src/verifiers/MockPqVerifier.sol";
import {PqDefaultAccount} from "../../src/fixtures/PqDefaultAccount.sol";
import {StealthWithdrawRelayer} from "../../src/relayer/StealthWithdrawRelayer.sol";

/// @author Sirius (@siriusthemaster)
/// @notice After migration harness (D-413). Adds the PQ default account (fixture 4, native),
///         the migration of fixtures 1 to 3 onto that account type at the same address, a
///         stealth account with a relayed withdrawal path, and runners for both matrices.
///         PQ signatures in the permit flows come from MockPqVerifier (a keyed test oracle with
///         the real key and signature sizes). The real verifier runtimes are exercised in
///         test/RealPqVerifier.t.sol. All secrets and keys are disposable test values.
abstract contract MigrationBase is HarnessBase {
    enum AMethod {
        OldEcdsa, // ECDSA permit signed with the old key BEFORE migration, submitted after
        Pq1271, // PQ signature checked through ERC-1271 isValidSignature
        PqVouch // PQ authorised vouch for the digest, then the dummy signature
    }

    enum SKind {
        Permit2Witness,
        Erc2612,
        Erc2612Bytes
    }

    enum SPhase {
        BeforeEcdsa,
        AfterOldEcdsa,
        AfterPq1271,
        AfterPqVouch
    }

    uint256 internal constant FEE = 1e16;
    uint256 internal constant NATIVE = 3; // index of fixture 4 (native PQ default account)

    bytes32 internal constant T_WITHDRAWAL =
        keccak256("Withdrawal(address recipient,uint256 amount,uint256 fee,address feeTo)");
    string internal constant T_WITNESS_STRING =
        "Withdrawal witness)TokenPermissions(address token,uint256 amount)Withdrawal(address recipient,uint256 amount,uint256 fee,address feeTo)";
    string internal constant T_WITNESS_STUB =
        "PermitWitnessTransferFrom(TokenPermissions permitted,address spender,uint256 nonce,uint256 deadline,";

    MockPqVerifier internal mockPq;
    PqDefaultAccount internal template;
    PqDefaultAccount internal nativePq;
    StealthWithdrawRelayer[3] internal relayers;

    address internal stealth;
    uint256 internal stealthKey;
    address internal recipient;
    address internal relayerOp;

    mapping(address account => bytes32) internal pqSecret;

    function setUp() public virtual override {
        super.setUp();
        mockPq = new MockPqVerifier();
        template = new PqDefaultAccount(address(this));

        for (uint256 i; i < 3; ++i) {
            pqSecret[fixtures[i].account] = keccak256(abi.encode("pq.secret", i));
        }

        nativePq = new PqDefaultAccount(address(this));
        pqSecret[address(nativePq)] = keccak256(abi.encode("pq.secret", NATIVE));
        nativePq.initialize(mockPq, mockPq.publicKey(PqAlg.LEAN, pqSecret[address(nativePq)]), registry);

        (stealth, stealthKey) = makeAddrAndKey("stealth.account");
        pqSecret[stealth] = keccak256(abi.encode("pq.secret.stealth"));
        recipient = makeAddr("stealth.recipient");
        relayerOp = makeAddr("relayer.operator");

        for (uint256 i; i < 3; ++i) {
            relayers[i] = new StealthWithdrawRelayer(envs[i].permit2);
            address[2] memory accts = [address(nativePq), stealth];
            for (uint256 j; j < 2; ++j) {
                envs[i].token.mint(accts[j], START_BALANCE);
                vm.prank(accts[j]);
                envs[i].token.approve(address(envs[i].permit2), type(uint256).max);
            }
        }
    }

    // ------------------------------------------------------------------ migration and PQ auth

    function _account(uint256 fi) internal view returns (address) {
        return fi < 3 ? fixtures[fi].account : address(nativePq);
    }

    function _label(uint256 fi) internal view returns (string memory) {
        return fi < 3 ? string.concat(fixtures[fi].label, " -> PQ") : "4 PQ default account";
    }

    /// @dev Migration model: replace the code at `a` with the PQ default account runtime and
    ///      initialise it with a leanSPHINCS key in the same step. Address, balances, token
    ///      allowances and Permit2 nonces stay as they were.
    function _migrate(address a) internal {
        vm.etch(a, address(template).code);
        PqDefaultAccount(a).initialize(mockPq, mockPq.publicKey(PqAlg.LEAN, pqSecret[a]), registry);
    }

    function _pqSign(address a, bytes32 message) internal returns (bytes memory) {
        return mockPq.sign(PqDefaultAccount(a).alg(), pqSecret[a], message);
    }

    function _pq1271Sig(address a, bytes32 hash) internal returns (bytes memory) {
        return _pqSign(a, PqDefaultAccount(a).message1271(hash));
    }

    /// @dev The relayer operator submits the vouch; the PQ signature authorises it.
    function _pqVouch(address a, bytes32 hash) internal {
        bytes memory sig = _pqSign(a, PqDefaultAccount(a).messageVouch(registry, hash));
        vm.prank(relayerOp);
        PqDefaultAccount(a).vouch(registry, hash, sig);
    }

    /// @dev Sign and submit a fresh PQ permit for `a` through ERC-1271 with its current key.
    function _pqPermit(Kind k, Style st, address a) internal returns (bool ok) {
        Env storage e = envs[uint256(st)];
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 d = _digest(k, e, a, AMOUNT, deadline, block.chainid);
        (ok,) = _submit(k, e, a, AMOUNT, deadline, _pq1271Sig(a, d));
    }

    function _ecdsa(uint256 key, bytes32 digest) internal pure returns (bytes memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(key, digest);
        return abi.encodePacked(r, s, v);
    }

    // ------------------------------------------------------------------ permit matrix after migration

    function _runAfter(Style st, uint256 fi, Kind k, AMethod m) internal returns (bool ok, uint256 gasUsed) {
        Env storage e = envs[uint256(st)];
        address owner = _account(fi);
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 digest = _digest(k, e, owner, AMOUNT, deadline, block.chainid);
        bytes memory sig;
        if (m == AMethod.OldEcdsa) sig = _ecdsa(fixtures[fi].key, digest); // signed before migration
        if (fi < 3) _migrate(owner);
        if (m == AMethod.Pq1271) {
            sig = _pq1271Sig(owner, digest);
        } else if (m == AMethod.PqVouch) {
            _pqVouch(owner, digest);
            sig = ModelEcrecover.dummySignature(owner);
        }
        (ok, gasUsed) = _submit(k, e, owner, AMOUNT, deadline, sig);
    }

    /// @dev Expected outcome after migration.
    ///      OldEcdsa: only L accepts, and only where ECRECOVER of the old key gives the owner
    ///      (fixtures 1 and 2). M sees code and asks ERC-1271, which knows no ECDSA. V applies
    ///      the migration rule of the model.
    ///      Pq1271: only M, and not through ERC-2612 v,r,s, which cannot carry a PQ signature.
    ///      PqVouch: only V.
    function _expectedAfter(Style st, uint256 fi, Kind k, AMethod m) internal pure returns (bool) {
        if (m == AMethod.OldEcdsa) return st == Style.Legacy && fi < 2;
        if (m == AMethod.Pq1271) return st == Style.Mixed && k != Kind.Erc2612;
        return st == Style.Vouch;
    }

    function _aMethodName(AMethod m) internal pure returns (string memory) {
        return m == AMethod.OldEcdsa
            ? "old ECDSA key, signed before migration"
            : m == AMethod.Pq1271 ? "PQ sig via ERC-1271" : "PQ vouch + dummy sig";
    }

    // ------------------------------------------------------------------ stealth withdrawal

    function _withdrawal() internal view returns (StealthWithdrawRelayer.Withdrawal memory) {
        return StealthWithdrawRelayer.Withdrawal(recipient, AMOUNT, FEE, relayerOp);
    }

    /// @dev Independent oracle side digest for the stealth withdrawal permit.
    function _stealthDigest(SKind k, Style st, StealthWithdrawRelayer.Withdrawal memory w, uint256 deadline)
        internal
        view
        returns (bytes32)
    {
        Env storage e = envs[uint256(st)];
        address relayer = address(relayers[uint256(st)]);
        uint256 total = w.amount + w.fee;
        if (k == SKind.Permit2Witness) {
            bytes32 domain = keccak256(abi.encode(T_DOMAIN_P2, keccak256("Permit2"), block.chainid, address(e.permit2)));
            bytes32 typeHash = keccak256(abi.encodePacked(T_WITNESS_STUB, T_WITNESS_STRING));
            bytes32 witness = keccak256(abi.encode(T_WITHDRAWAL, w.recipient, w.amount, w.fee, w.feeTo));
            bytes32 sh = keccak256(
                abi.encode(
                    typeHash,
                    keccak256(abi.encode(T_TOKEN_PERMS, address(e.token), total)),
                    relayer,
                    uint256(0),
                    deadline,
                    witness
                )
            );
            return keccak256(abi.encodePacked("\x19\x01", domain, sh));
        }
        bytes32 d2612 = keccak256(
            abi.encode(T_DOMAIN_2612, keccak256("Harness Token"), keccak256("1"), block.chainid, address(e.token))
        );
        bytes32 sh2612 =
            keccak256(abi.encode(T_PERMIT_2612, stealth, relayer, total, e.token.nonces(stealth), deadline));
        return keccak256(abi.encodePacked("\x19\x01", d2612, sh2612));
    }

    function _stealthSubmit(
        SKind k,
        Style st,
        StealthWithdrawRelayer.Withdrawal memory w,
        uint256 deadline,
        bytes memory sig
    ) internal returns (bool ok, uint256 gasUsed) {
        StealthWithdrawRelayer relayer = relayers[uint256(st)];
        address token = address(envs[uint256(st)].token);
        bytes memory data;
        if (k == SKind.Permit2Witness) {
            data = abi.encodeCall(StealthWithdrawRelayer.withdrawPermit2, (stealth, token, 0, deadline, w, sig));
        } else if (k == SKind.Erc2612) {
            (bytes32 r, bytes32 s, uint8 v) = _split(sig);
            data = abi.encodeCall(
                StealthWithdrawRelayer.withdraw2612, (stealth, envs[uint256(st)].token, deadline, w, v, r, s)
            );
        } else {
            data = abi.encodeCall(
                StealthWithdrawRelayer.withdraw2612Bytes, (stealth, envs[uint256(st)].token, deadline, w, sig)
            );
        }
        (ok, gasUsed) = meter.measure(address(relayer), data, relayerOp);
    }

    function _runStealth(Style st, SKind k, SPhase p) internal returns (bool ok, uint256 gasUsed) {
        StealthWithdrawRelayer.Withdrawal memory w = _withdrawal();
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 digest = _stealthDigest(k, st, w, deadline);
        bytes memory sig;
        if (p == SPhase.BeforeEcdsa || p == SPhase.AfterOldEcdsa) sig = _ecdsa(stealthKey, digest);
        if (p != SPhase.BeforeEcdsa) _migrate(stealth);
        if (p == SPhase.AfterPq1271) {
            sig = _pq1271Sig(stealth, digest);
        } else if (p == SPhase.AfterPqVouch) {
            _pqVouch(stealth, digest);
            sig = ModelEcrecover.dummySignature(stealth);
        }
        (ok, gasUsed) = _stealthSubmit(k, st, w, deadline, sig);
    }

    function _expectedStealth(Style st, SKind k, SPhase p) internal pure returns (bool) {
        if (p == SPhase.BeforeEcdsa) return true; // plain EOA with an ECDSA stealth key
        if (p == SPhase.AfterOldEcdsa) return st == Style.Legacy;
        if (p == SPhase.AfterPq1271) return st == Style.Mixed && k != SKind.Erc2612;
        return st == Style.Vouch;
    }

    function _sKindName(SKind k) internal pure returns (string memory) {
        return k == SKind.Permit2Witness
            ? "Permit2 SignatureTransfer + witness"
            : k == SKind.Erc2612 ? "ERC-2612 permit" : "ERC-2612 permit (bytes sig)";
    }

    /// @dev The auth method half of _sPhaseName, for the JSON rows.
    function _sAuthName(SPhase p) internal pure returns (string memory) {
        return p == SPhase.BeforeEcdsa
            ? "ECDSA stealth key"
            : p == SPhase.AfterOldEcdsa
                ? "old ECDSA key, signed before migration"
                : p == SPhase.AfterPq1271 ? "PQ sig via ERC-1271" : "PQ vouch + dummy sig";
    }

    function _sPhaseName(SPhase p) internal pure returns (string memory) {
        return p == SPhase.BeforeEcdsa
            ? "before | ECDSA stealth key"
            : p == SPhase.AfterOldEcdsa
                ? "after | old ECDSA key, signed before migration"
                : p == SPhase.AfterPq1271 ? "after | PQ sig via ERC-1271" : "after | PQ vouch + dummy sig";
    }
}
