// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {Style, ModelEcrecover} from "../../src/verifiers/SigCheck.sol";
import {VouchRegistry} from "../../src/verifiers/VouchRegistry.sol";
import {MockERC20Permit} from "../../src/mocks/MockERC20Permit.sol";
import {MockPermit2} from "../../src/mocks/MockPermit2.sol";
import {SmartWallet1271} from "../../src/fixtures/SmartWallet1271.sol";
import {Delegate7702} from "../../src/fixtures/Delegate7702.sol";
import {GasMeter} from "./GasMeter.sol";

/// @author Sirius (@siriusthemaster)
/// @notice Shared harness: one registry, one (token, permit2) pair per verifier style,
///         three account fixtures, independent EIP-712 digest builders and a generic runner.
///         All keys are disposable test keys derived with makeAddrAndKey.
abstract contract HarnessBase is Test {
    enum Kind {
        Permit2Single,
        Permit2Transfer,
        Erc2612,
        Erc2612Bytes // D-413: ERC-2612 `bytes signature` overload, used by the after-migration rows
    }

    enum Method {
        Ecdsa,
        Vouch
    }

    enum Mut {
        None,
        WrongSigner,
        Replay,
        Expired,
        WrongChain,
        TamperedAmount
    }

    enum Fix {
        PlainEoa,
        Delegated7702,
        Wallet1271
    }

    struct Fixture {
        string label;
        address account; // the permit owner
        uint256 key; // disposable ECDSA key that authorises for this account
    }

    struct Env {
        MockERC20Permit token;
        MockPermit2 permit2;
    }

    // Independent copies of the type strings (oracle side, not read from the mocks).
    bytes32 internal constant T_DOMAIN_2612 =
        keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");
    bytes32 internal constant T_DOMAIN_P2 =
        keccak256("EIP712Domain(string name,uint256 chainId,address verifyingContract)");
    bytes32 internal constant T_PERMIT_2612 =
        keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)");
    bytes32 internal constant T_DETAILS =
        keccak256("PermitDetails(address token,uint160 amount,uint48 expiration,uint48 nonce)");
    bytes32 internal constant T_SINGLE = keccak256(
        "PermitSingle(PermitDetails details,address spender,uint256 sigDeadline)PermitDetails(address token,uint160 amount,uint48 expiration,uint48 nonce)"
    );
    bytes32 internal constant T_TOKEN_PERMS = keccak256("TokenPermissions(address token,uint256 amount)");
    bytes32 internal constant T_TRANSFER = keccak256(
        "PermitTransferFrom(TokenPermissions permitted,address spender,uint256 nonce,uint256 deadline)TokenPermissions(address token,uint256 amount)"
    );

    uint256 internal constant AMOUNT = 1e18;
    uint256 internal constant START_BALANCE = 100e18;

    VouchRegistry internal registry;
    Env[3] internal envs;
    Fixture[3] internal fixtures;

    Delegate7702 internal delegateImpl;
    SmartWallet1271 internal wallet;
    SmartWallet1271 internal attackerWallet;

    GasMeter internal meter;
    address internal spender;
    address internal attacker;
    uint256 internal attackerKey;

    function setUp() public virtual {
        vm.warp(1_767_225_600); // fixed timestamp for deterministic deadlines
        registry = new VouchRegistry();
        meter = new GasMeter();
        for (uint256 i; i < 3; ++i) {
            envs[i].token = new MockERC20Permit(Style(i), registry);
            envs[i].permit2 = new MockPermit2(Style(i), registry);
        }

        spender = makeAddr("spender");
        (attacker, attackerKey) = makeAddrAndKey("attacker");
        attackerWallet = new SmartWallet1271(attacker);

        // Fixture 1: plain EOA, no code.
        (address eoa, uint256 eoaKey) = makeAddrAndKey("fixture1.plainEoa");
        fixtures[0] = Fixture("1 plain EOA", eoa, eoaKey);

        // Fixture 2: EIP-7702 delegated EOA (real delegation designator via the cheatcode).
        (address dEoa, uint256 dKey) = makeAddrAndKey("fixture2.delegated7702");
        delegateImpl = new Delegate7702();
        vm.signAndAttachDelegation(address(delegateImpl), dKey);
        require(Delegate7702(dEoa).ping(), "delegation not active");
        fixtures[1] = Fixture("2 EIP-7702 EOA", dEoa, dKey);

        // Fixture 3: ERC-1271 smart contract wallet owned by a disposable ECDSA key.
        (address owner3, uint256 key3) = makeAddrAndKey("fixture3.walletOwner");
        wallet = new SmartWallet1271(owner3);
        fixtures[2] = Fixture("3 ERC-1271 wallet", address(wallet), key3);

        for (uint256 i; i < 3; ++i) {
            for (uint256 j; j < 3; ++j) {
                address acct = fixtures[j].account;
                envs[i].token.mint(acct, START_BALANCE);
                vm.prank(acct);
                envs[i].token.approve(address(envs[i].permit2), type(uint256).max);
            }
        }
    }

    // ------------------------------------------------------------------ digests

    function _digest(Kind k, Env storage e, address owner, uint256 amount, uint256 deadline, uint256 chainId)
        internal
        view
        returns (bytes32)
    {
        if (k == Kind.Erc2612 || k == Kind.Erc2612Bytes) {
            bytes32 domain = keccak256(
                abi.encode(T_DOMAIN_2612, keccak256("Harness Token"), keccak256("1"), chainId, address(e.token))
            );
            bytes32 sh = keccak256(abi.encode(T_PERMIT_2612, owner, spender, amount, e.token.nonces(owner), deadline));
            return keccak256(abi.encodePacked("\x19\x01", domain, sh));
        }
        bytes32 p2Domain = keccak256(abi.encode(T_DOMAIN_P2, keccak256("Permit2"), chainId, address(e.permit2)));
        bytes32 structHash;
        if (k == Kind.Permit2Single) {
            (,, uint48 nonce) = e.permit2.allowance(owner, address(e.token), spender);
            structHash = keccak256(
                abi.encode(
                    T_SINGLE,
                    keccak256(abi.encode(T_DETAILS, address(e.token), uint160(amount), uint48(deadline), nonce)),
                    spender,
                    deadline
                )
            );
        } else {
            structHash = keccak256(
                abi.encode(
                    T_TRANSFER,
                    keccak256(abi.encode(T_TOKEN_PERMS, address(e.token), amount)),
                    spender,
                    uint256(0),
                    deadline
                )
            );
        }
        return keccak256(abi.encodePacked("\x19\x01", p2Domain, structHash));
    }

    // ------------------------------------------------------------------ auth

    /// @dev Produce the authorisation for `f` over `digest` with method `m`.
    ///      wrongSigner: ECDSA by the attacker key, or a vouch by the attacker wallet while
    ///      the dummy still names the victim account.
    function _auth(Fix fi, Method m, bytes32 digest, bool wrongSigner) internal returns (bytes memory) {
        Fixture storage f = fixtures[uint256(fi)];
        if (m == Method.Ecdsa) {
            (uint8 v, bytes32 r, bytes32 s) = vm.sign(wrongSigner ? attackerKey : f.key, digest);
            return abi.encodePacked(r, s, v);
        }
        if (wrongSigner) {
            vm.prank(attacker);
            attackerWallet.vouch(registry, digest);
        } else {
            _vouch(fi, digest);
        }
        return ModelEcrecover.dummySignature(f.account);
    }

    function _vouch(Fix fi, bytes32 digest) internal {
        Fixture storage f = fixtures[uint256(fi)];
        if (fi == Fix.PlainEoa) {
            // A plain EOA has no code, so the model registry refuses its vouch.
            vm.prank(f.account);
            vm.expectRevert(abi.encodeWithSelector(VouchRegistry.VouchRequiresCode.selector, f.account));
            registry.vouch(digest);
        } else if (fi == Fix.Delegated7702) {
            vm.prank(f.account);
            Delegate7702(f.account).vouch(registry, digest);
        } else {
            vm.prank(vm.addr(f.key));
            wallet.vouch(registry, digest);
        }
    }

    // ------------------------------------------------------------------ submit

    function _submit(Kind k, Env storage e, address owner, uint256 amount, uint256 deadline, bytes memory sig)
        internal
        returns (bool ok, uint256 gasUsed)
    {
        bytes memory data;
        address target;
        address sender;
        if (k == Kind.Erc2612) {
            (bytes32 r, bytes32 s, uint8 v) = _split(sig);
            target = address(e.token);
            data = abi.encodeWithSignature(
                "permit(address,address,uint256,uint256,uint8,bytes32,bytes32)",
                owner,
                spender,
                amount,
                deadline,
                v,
                r,
                s
            );
        } else if (k == Kind.Erc2612Bytes) {
            target = address(e.token);
            data = abi.encodeWithSignature(
                "permit(address,address,uint256,uint256,bytes)", owner, spender, amount, deadline, sig
            );
        } else if (k == Kind.Permit2Single) {
            target = address(e.permit2);
            MockPermit2.PermitSingle memory p = MockPermit2.PermitSingle(
                MockPermit2.PermitDetails(address(e.token), uint160(amount), uint48(deadline), 0), spender, deadline
            );
            data = abi.encodeCall(MockPermit2.permit, (owner, p, sig));
        } else {
            target = address(e.permit2);
            MockPermit2.PermitTransferFrom memory p =
                MockPermit2.PermitTransferFrom(MockPermit2.TokenPermissions(address(e.token), amount), 0, deadline);
            MockPermit2.SignatureTransferDetails memory d = MockPermit2.SignatureTransferDetails(spender, amount);
            data = abi.encodeCall(MockPermit2.permitTransferFrom, (p, d, owner, sig));
            sender = spender;
        }
        (ok, gasUsed) = meter.measure(target, data, sender);
    }

    /// @dev Single run of one (style, fixture, kind, method) cell with one mutation.
    ///      Returns whether the final submission was accepted and its gas.
    function _run(Style st, Fix fi, Kind k, Method m, Mut mut) internal returns (bool ok, uint256 gasUsed) {
        Env storage e = envs[uint256(st)];
        address owner = fixtures[uint256(fi)].account;
        uint256 deadline = block.timestamp + 1 hours;
        uint256 signChain = mut == Mut.WrongChain ? block.chainid + 1 : block.chainid;
        bytes32 digest = _digest(k, e, owner, AMOUNT, deadline, signChain);
        bytes memory sig = _auth(fi, m, digest, mut == Mut.WrongSigner);
        uint256 submitAmount = mut == Mut.TamperedAmount ? AMOUNT + 1 : AMOUNT;
        if (mut == Mut.Expired) vm.warp(deadline + 1);
        (ok, gasUsed) = _submit(k, e, owner, submitAmount, deadline, sig);
        if (mut == Mut.Replay) {
            require(ok, "replay precondition: first submission must succeed");
            (ok, gasUsed) = _submit(k, e, owner, submitAmount, deadline, sig);
        }
    }

    /// @dev Expected baseline outcome before any PQ migration.
    function _expected(Style st, Fix fi, Method m) internal pure returns (bool) {
        if (m == Method.Vouch) {
            // Only V knows the dummy signature, and only accounts with code can vouch.
            return st == Style.Vouch && fi != Fix.PlainEoa;
        }
        if (fi == Fix.Wallet1271) {
            // The wallet holds no key of its own: only the ERC-1271 path accepts it.
            return st == Style.Mixed;
        }
        // EOA key exists: L and V recover it, M uses ECRECOVER (no code) or the 7702
        // delegate's isValidSignature, which checks the same key.
        return true;
    }

    // ------------------------------------------------------------------ JSON rows (D-414)

    /// @dev One matrix row as a JSON array: four label cells, result, gas (null if rejected).
    ///      Labels never contain quotes or backslashes, so plain quoting is enough.
    function _jrow(string memory a, string memory b, string memory c, string memory d, bool ok, uint256 gasUsed)
        internal
        pure
        returns (string memory)
    {
        return string.concat(
            "[\"",
            a,
            "\",\"",
            b,
            "\",\"",
            c,
            "\",\"",
            d,
            "\",",
            ok ? "\"accepted\"," : "\"rejected\",",
            ok ? vm.toString(gasUsed) : "null",
            "]"
        );
    }

    /// @dev Append `row` to a JSON array body.
    function _jappend(string memory rows, string memory row) internal pure returns (string memory) {
        return bytes(rows).length == 0 ? string.concat("  ", row) : string.concat(rows, ",\n  ", row);
    }

    /// @dev Write a matrix fragment; scripts/matrix.py merges the fragments into docs/matrix.json.
    function _jwrite(string memory path, string memory rows) internal {
        vm.writeFile(path, string.concat("{\"rows\": [\n", rows, "\n]}\n"));
    }

    function _split(bytes memory sig) internal pure returns (bytes32 r, bytes32 s, uint8 v) {
        assembly ("memory-safe") {
            r := mload(add(sig, 0x20))
            s := mload(add(sig, 0x40))
            v := byte(0, mload(add(sig, 0x60)))
        }
    }

    function _styleName(Style st) internal pure returns (string memory) {
        return
            st == Style.Legacy ? "L legacy ECRECOVER" : st == Style.Mixed ? "M mixed ECRECOVER/1271" : "V vouch (model)";
    }

    function _kindName(Kind k) internal pure returns (string memory) {
        return k == Kind.Permit2Single
            ? "Permit2 PermitSingle"
            : k == Kind.Permit2Transfer
                ? "Permit2 SignatureTransfer"
                : k == Kind.Erc2612 ? "ERC-2612 permit" : "ERC-2612 permit (bytes sig)";
    }

    function _methodName(Method m) internal pure returns (string memory) {
        return m == Method.Ecdsa ? "ECDSA key" : "vouch + dummy sig";
    }
}
