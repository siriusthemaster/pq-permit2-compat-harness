// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {MigrationBase} from "./utils/MigrationBase.sol";
import {SigCheckProbe} from "./utils/SigCheckProbe.sol";
import {Style, ModelEcrecover} from "../src/verifiers/SigCheck.sol";
import {VouchRegistry} from "../src/verifiers/VouchRegistry.sol";
import {IERC1271} from "../src/interfaces/IERC1271.sol";
import {MockPermit2} from "../src/mocks/MockPermit2.sol";
import {Delegate7702} from "../src/fixtures/Delegate7702.sol";

/// @author Sirius (@siriusthemaster)
/// @notice D-414 fuzz over permit fields and vouch state.
///
///         Property (headline): no combination of inputs makes a permit valid for a signer
///         unless at least one of these holds for the exact digest the verifier checks:
///           (a) ECDSA: the real ECRECOVER of (digest, v, r, s) returns the signer,
///           (b) ERC-1271: the signer has code and its isValidSignature(digest, sig) returns
///               the magic value,
///           (c) vouch: the signer vouched for exactly that digest in the local VouchRegistry
///               model.
///
///         Each fuzz run also checks the exact per style rule (L, M, V), so the fuzz would also
///         catch a verifier that rejects too much, not only one that accepts too much.
///
///         Fuzzed: verifier style, signer or permit owner (all four fixture accounts, migrated
///         or not, an attacker wallet, a free ECDSA key, an arbitrary address), digest, permit
///         fields (spender, amount, deadline, nonce, expiration, chain id), which single field
///         differs between the signed and the submitted permit, expiry, authorisation method
///         (ECDSA by any pool key, high-s ECDSA, PQ ERC-1271, vouch plus dummy, corrupted dummy,
///         raw bytes), and the vouch state (up to three vouches by any actor for the exact,
///         a near miss or an unrelated hash). All keys are disposable test keys.
contract FuzzTest is MigrationBase {
    uint256 internal constant N_SECP = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141;
    uint256 internal constant POOL = 6; // fixtures 1..3, native PQ account, attacker wallet, free key

    SigCheckProbe internal probe;
    bool[3] internal migrated;

    struct SigIn {
        uint8 mode;
        bool bySigner; // bias: the signature comes from the signer itself (when it is a pool actor)
        uint8 actor;
        uint8 hashChoice;
        uint8 corrupt;
        bytes raw;
    }

    struct VouchIn {
        uint8 count;
        uint8[3] actor;
        uint8[3] hashChoice;
    }

    /// @dev Permit fields as the verifier sees them (submitted) or as they were authorised (signed).
    struct F {
        address owner;
        address spender;
        uint256 amount;
        uint256 deadline;
        uint256 nonce;
        uint48 expiration;
        uint256 chainId;
    }

    struct O {
        bool ecdsaOk;
        bool erc1271Ok;
        bool vouched;
        bool exact;
    }

    struct PermitIn {
        uint8 style;
        uint8 kind;
        uint8 ownerIdx;
        address spender;
        uint256 amount;
        uint256 deadlineOffset;
        uint256 transferNonce;
        uint48 expiration;
        uint8 tamper; // % 10: 1 amount, 2 spender, 3 deadline, 4 nonce, 5 chain id, else none
        uint8 expired; // % 4 == 0: warp past the deadline before submission
    }

    struct AuthIn {
        uint8 mode; // 0 ECDSA, 1 PQ ERC-1271, 2 vouch + dummy, 3 raw bytes
        bool authIsOwner;
        uint8 actor;
        bool dummyNamesActor;
        bytes raw;
        bool extraVouch;
        uint8 extraActor;
        uint8 extraHash; // 0 signed digest, 1 submitted digest, 2 unrelated hash
        bytes32 unrelated;
    }

    function setUp() public override {
        super.setUp();
        probe = new SigCheckProbe();
    }

    // ================================================================== fuzz tests

    /// @notice SigCheck level: the exact library the mocks call, with fuzzed digest, signer,
    ///         signature and vouch state.
    function testFuzz_sigCheckNeedsEcdsaOr1271OrVouch(
        uint8 style,
        uint8 signerIdx,
        address arb,
        uint256 freeKey,
        bytes32 hash,
        bytes32 other,
        uint8 migrateBits,
        VouchIn memory vin,
        SigIn memory sin
    ) public {
        freeKey = bound(freeKey, 1, N_SECP - 1);
        _applyMigrations(migrateBits);
        for (uint256 i; i < vin.count % 4; ++i) {
            _vouchAs(vin.actor[i] % POOL, _pick(vin.hashChoice[i], hash, other), freeKey);
        }
        Style st = Style(style % 3);
        address signer = signerIdx % 7 == 6 ? arb : _actorAddr(signerIdx % 7, freeKey);
        if (sin.bySigner && signerIdx % 7 < POOL) sin.actor = signerIdx;
        bytes memory sig = _buildSig(sin, hash, other, freeKey);

        bool ok = probe.isValid(st, registry, signer, hash, sig);
        O memory o = _oracle(st, signer, hash, sig);
        if (ok) assertTrue(o.ecdsaOk || o.erc1271Ok || o.vouched, "accepted without ECDSA, ERC-1271 or vouch");
        assertEq(ok, o.exact, "per style rule");
    }

    /// @notice Permit level: full Permit2 PermitSingle, Permit2 SignatureTransfer, ERC-2612 and
    ///         ERC-2612 bytes submissions through the mocks, with fuzzed permit fields, one
    ///         fuzzed field changed between signing and submission, and fuzzed vouch state.
    function testFuzz_permitNeedsEcdsaOr1271OrVouch(uint8 migrateBits, PermitIn memory p, AuthIn memory a) public {
        _permitCase(migrateBits, p, a, 0);
    }

    // ================================================================== reachability

    /// @notice The fuzz bodies are not vacuous: with untampered fields the same code paths
    ///         accept the three legitimate authorisations (ECDSA, PQ ERC-1271, vouch).
    function test_fuzzBodiesReachAccept() public {
        PermitIn memory p;
        p.spender = spender;
        p.amount = AMOUNT;
        p.deadlineOffset = 1 hours;
        p.transferNonce = 7;
        p.expiration = uint48(block.timestamp + 1 days);
        p.expired = 1;
        AuthIn memory a;
        a.authIsOwner = true;
        for (uint8 k; k < 4; ++k) {
            p.kind = k;
            uint256 snap = vm.snapshotState();
            // ECDSA, plain EOA, style L
            p.style = 0;
            p.ownerIdx = 0;
            a.mode = 0;
            assertTrue(_permitCase(0, p, a, 1), "ECDSA path");
            vm.revertToState(snap);
            // vouch + dummy, migrated 7702 EOA, style V
            p.style = 2;
            p.ownerIdx = 1;
            a.mode = 2;
            assertTrue(_permitCase(2, p, a, 1), "vouch path");
            vm.revertToState(snap);
            // PQ via ERC-1271, native PQ account, style M (not ERC-2612 v,r,s)
            p.style = 1;
            p.ownerIdx = 3;
            a.mode = 1;
            bool carriesPq = k != uint8(Kind.Erc2612);
            assertEq(_permitCase(0, p, a, carriesPq ? 1 : 0), carriesPq, "PQ ERC-1271 path");
            vm.revertToState(snap);
        }
    }

    // ================================================================== permit case

    /// @dev Runs one permit case and asserts the property. `mustAccept` 1 adds an assertion
    ///      that the oracle expects acceptance (used by the reachability test).
    function _permitCase(uint8 migrateBits, PermitIn memory p, AuthIn memory a, uint256 mustAccept)
        internal
        returns (bool ok)
    {
        vm.assume(p.spender != address(0));
        _applyMigrations(migrateBits);
        Style st = Style(p.style % 3);
        Kind k = Kind(p.kind % 4);
        Env storage e = envs[uint256(st)];
        uint256 ownerIdx = p.ownerIdx % 4;

        F memory sub;
        sub.owner = _actorAddr(ownerIdx, 1);
        sub.spender = p.spender;
        sub.amount = bound(p.amount, 1, START_BALANCE);
        sub.deadline = block.timestamp + bound(p.deadlineOffset, 0, 365 days);
        sub.nonce = k == Kind.Permit2Transfer ? p.transferNonce : 0;
        sub.expiration = p.expiration;
        sub.chainId = block.chainid;

        F memory sgn = _tamper(sub, p.tamper % 10);
        bytes32 dSub = _fdigest(k, e, sub);
        bytes memory sig = _permitAuthAll(a, ownerIdx, sub.owner, _fdigest(k, e, sgn), dSub);
        if (k == Kind.Erc2612) sig = _as65(sig); // the v,r,s entry point only carries 65 bytes

        O memory o = _oracle(st, sub.owner, dSub, sig);
        bool expired = p.expired % 4 == 0;
        if (expired) vm.warp(sub.deadline + 1);
        ok = _fsubmit(k, e, sub, sig);

        if (ok) assertTrue(o.ecdsaOk || o.erc1271Ok || o.vouched, "permit accepted without ECDSA, ERC-1271 or vouch");
        assertEq(ok, o.exact && !expired, "permit outcome");
        if (mustAccept == 1) assertTrue(o.exact, "oracle expects accept");
    }

    /// @dev Authorisation over the signed digest, then the optional extra vouch.
    function _permitAuthAll(AuthIn memory a, uint256 ownerIdx, address owner, bytes32 dSgn, bytes32 dSub)
        internal
        returns (bytes memory sig)
    {
        uint256 freeKey = uint256(keccak256(abi.encode(a.unrelated, "free"))) % (N_SECP - 1) + 1;
        uint256 actor = a.authIsOwner ? ownerIdx : a.actor % POOL;
        sig = _permitAuth(a, actor, owner, dSgn, freeKey);
        if (a.extraVouch) {
            bytes32 h = a.extraHash % 3 == 0 ? dSgn : a.extraHash % 3 == 1 ? dSub : a.unrelated;
            _vouchAs(a.extraActor % POOL, h, freeKey);
        }
    }

    function _permitAuth(AuthIn memory a, uint256 actor, address owner, bytes32 dSgn, uint256 freeKey)
        internal
        returns (bytes memory)
    {
        uint256 mode = a.mode % 4;
        address actorAddr = _actorAddr(actor, freeKey);
        if (mode == 0) return _ecdsa(_actorKey(actor, freeKey), dSgn);
        if (mode == 1) return _isPq(actorAddr) ? _pq1271Sig(actorAddr, dSgn) : a.raw;
        if (mode == 2) {
            _vouchAs(actor, dSgn, freeKey);
            return ModelEcrecover.dummySignature(a.dummyNamesActor ? actorAddr : owner);
        }
        return a.raw;
    }

    // ================================================================== oracle

    /// @dev Independent oracle. ecdsaOk, erc1271Ok and vouched are the three ways a signer can
    ///      authorise a digest. exact is the full per style rule the verifier must implement.
    function _oracle(Style st, address signer, bytes32 hash, bytes memory sig) internal view returns (O memory o) {
        if (signer == address(0)) return o; // nothing authorises the zero address
        bool hasCode = signer.code.length != 0;
        bool isDummy;
        bool dummyNamesSigner;
        if (sig.length == 65) {
            (bytes32 r, bytes32 s, uint8 v) = _split(sig);
            o.ecdsaOk = ecrecover(hash, v, r, s) == signer;
            isDummy = v == 0 && s == bytes32(0);
            dummyNamesSigner = isDummy && r == bytes32(uint256(uint160(signer)));
        }
        if (hasCode) {
            (bool success, bytes memory ret) = signer.staticcall(abi.encodeCall(IERC1271.isValidSignature, (hash, sig)));
            o.erc1271Ok = success && ret.length >= 32 && abi.decode(ret, (bytes4)) == IERC1271.isValidSignature.selector;
        }
        o.vouched = registry.isVouched(signer, hash);

        if (st == Style.Legacy) {
            o.exact = o.ecdsaOk;
        } else if (st == Style.Mixed) {
            o.exact = hasCode ? o.erc1271Ok : o.ecdsaOk;
        } else {
            o.exact = isDummy ? (dummyNamesSigner && o.vouched) : (o.ecdsaOk && !registry.isEcdsaRetired(signer));
        }
    }

    // ================================================================== permit fields

    function _tamper(F memory sub, uint256 t) internal pure returns (F memory sgn) {
        sgn = F(sub.owner, sub.spender, sub.amount, sub.deadline, sub.nonce, sub.expiration, sub.chainId);
        unchecked {
            if (t == 1) sgn.amount = sub.amount + 1;
            if (t == 2) sgn.spender = address(uint160(sub.spender) ^ 1);
            if (t == 3) sgn.deadline = sub.deadline + 1;
            if (t == 4) sgn.nonce = sub.nonce + 1;
            if (t == 5) sgn.chainId = sub.chainId + 1;
        }
    }

    /// @dev Oracle side EIP-712 digest over every field (type strings from HarnessBase).
    function _fdigest(Kind k, Env storage e, F memory f) internal view returns (bytes32) {
        if (k == Kind.Erc2612 || k == Kind.Erc2612Bytes) {
            bytes32 domain = keccak256(
                abi.encode(T_DOMAIN_2612, keccak256("Harness Token"), keccak256("1"), f.chainId, address(e.token))
            );
            bytes32 sh = keccak256(abi.encode(T_PERMIT_2612, f.owner, f.spender, f.amount, f.nonce, f.deadline));
            return keccak256(abi.encodePacked("\x19\x01", domain, sh));
        }
        bytes32 p2Domain = keccak256(abi.encode(T_DOMAIN_P2, keccak256("Permit2"), f.chainId, address(e.permit2)));
        bytes32 structHash;
        if (k == Kind.Permit2Single) {
            structHash = keccak256(
                abi.encode(
                    T_SINGLE,
                    keccak256(
                        abi.encode(T_DETAILS, address(e.token), uint160(f.amount), f.expiration, uint48(f.nonce))
                    ),
                    f.spender,
                    f.deadline
                )
            );
        } else {
            structHash = keccak256(
                abi.encode(
                    T_TRANSFER,
                    keccak256(abi.encode(T_TOKEN_PERMS, address(e.token), f.amount)),
                    f.spender,
                    f.nonce,
                    f.deadline
                )
            );
        }
        return keccak256(abi.encodePacked("\x19\x01", p2Domain, structHash));
    }

    function _fsubmit(Kind k, Env storage e, F memory f, bytes memory sig) internal returns (bool ok) {
        bytes memory data;
        address target = address(e.permit2);
        if (k == Kind.Erc2612) {
            (bytes32 r, bytes32 s, uint8 v) = _split(sig);
            target = address(e.token);
            data = abi.encodeWithSignature(
                "permit(address,address,uint256,uint256,uint8,bytes32,bytes32)",
                f.owner,
                f.spender,
                f.amount,
                f.deadline,
                v,
                r,
                s
            );
        } else if (k == Kind.Erc2612Bytes) {
            target = address(e.token);
            data = abi.encodeWithSignature(
                "permit(address,address,uint256,uint256,bytes)", f.owner, f.spender, f.amount, f.deadline, sig
            );
        } else if (k == Kind.Permit2Single) {
            MockPermit2.PermitSingle memory ps = MockPermit2.PermitSingle(
                MockPermit2.PermitDetails(address(e.token), uint160(f.amount), f.expiration, uint48(f.nonce)),
                f.spender,
                f.deadline
            );
            data = abi.encodeCall(MockPermit2.permit, (f.owner, ps, sig));
        } else {
            MockPermit2.PermitTransferFrom memory pt = MockPermit2.PermitTransferFrom(
                MockPermit2.TokenPermissions(address(e.token), f.amount), f.nonce, f.deadline
            );
            MockPermit2.SignatureTransferDetails memory d = MockPermit2.SignatureTransferDetails(f.spender, f.amount);
            data = abi.encodeCall(MockPermit2.permitTransferFrom, (pt, d, f.owner, sig));
            vm.prank(f.spender);
        }
        (ok,) = target.call(data);
    }

    // ================================================================== actors and state

    function _applyMigrations(uint8 bits) internal {
        for (uint256 i; i < 3; ++i) {
            if ((bits >> i) & 1 == 1) {
                _migrate(fixtures[i].account);
                migrated[i] = true;
            }
        }
    }

    function _actorAddr(uint256 i, uint256 freeKey) internal view returns (address) {
        if (i < 3) return fixtures[i].account;
        if (i == 3) return address(nativePq);
        if (i == 4) return address(attackerWallet);
        return vm.addr(freeKey);
    }

    function _actorKey(uint256 i, uint256 freeKey) internal view returns (uint256) {
        if (i < 3) return fixtures[i].key;
        if (i == 4) return attackerKey;
        return freeKey; // the native PQ account has no ECDSA key; any key is an outsider
    }

    function _isPq(address a) internal view returns (bool) {
        if (a == address(nativePq)) return true;
        for (uint256 i; i < 3; ++i) {
            if (migrated[i] && fixtures[i].account == a) return true;
        }
        return false;
    }

    /// @dev Vouch for `hash` as pool actor `i` through whatever path that actor has. Plain EOAs
    ///      have no code; the registry must refuse them.
    function _vouchAs(uint256 i, bytes32 hash, uint256 freeKey) internal {
        address a = _actorAddr(i, freeKey);
        if (_isPq(a)) {
            _pqVouch(a, hash);
        } else if (i == 1) {
            vm.prank(a);
            Delegate7702(a).vouch(registry, hash);
        } else if (i == 2) {
            vm.prank(vm.addr(fixtures[2].key));
            wallet.vouch(registry, hash);
        } else if (i == 4) {
            vm.prank(attacker);
            attackerWallet.vouch(registry, hash);
        } else {
            vm.prank(a);
            (bool ok,) = address(registry).call(abi.encodeCall(VouchRegistry.vouch, (hash)));
            assertFalse(ok, "an account without code vouched");
        }
    }

    /// @dev % 4: 0 and 3 the exact hash, 1 a one bit near miss, 2 an unrelated hash.
    function _pick(uint8 choice, bytes32 exact, bytes32 other) internal pure returns (bytes32) {
        uint256 c = choice % 4;
        return c == 1 ? exact ^ bytes32(uint256(1)) : c == 2 ? other : exact;
    }

    function _buildSig(SigIn memory sin, bytes32 hash, bytes32 other, uint256 freeKey)
        internal
        returns (bytes memory sig)
    {
        uint256 mode = sin.mode % 5;
        uint256 actor = sin.actor % POOL;
        address actorAddr = _actorAddr(actor, freeKey);
        bytes32 h = _pick(sin.hashChoice, hash, other);
        if (mode == 0) return sin.raw;
        if (mode == 1) return _ecdsa(_actorKey(actor, freeKey), h);
        if (mode == 2) {
            sig = ModelEcrecover.dummySignature(actorAddr);
            uint256 c = sin.corrupt % 5;
            if (c == 1) sig[64] = 0x01; // v = 1
            if (c == 2) sig[63] = 0x01; // s = 1
            if (c == 3) sig[0] = 0x01; // high bits of r set
            if (c == 4) {
                assembly ("memory-safe") {
                    mstore(sig, 64)
                }
            }
            return sig;
        }
        if (mode == 3) return _isPq(actorAddr) ? _pq1271Sig(actorAddr, h) : sin.raw;
        // mode 4: high-s twin of a real ECDSA signature
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(_actorKey(actor, freeKey), h);
        return abi.encodePacked(r, bytes32(N_SECP - uint256(s)), v == 27 ? uint8(28) : uint8(27));
    }

    /// @dev Exactly 65 bytes, zero padded or truncated, so split and re-pack are deterministic.
    function _as65(bytes memory sig) internal pure returns (bytes memory out) {
        out = new bytes(65);
        for (uint256 i; i < 65 && i < sig.length; ++i) {
            out[i] = sig[i];
        }
    }
}
